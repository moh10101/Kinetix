param([switch]$SelfTest)
$ErrorActionPreference = 'Stop'
[System.Threading.Thread]::CurrentThread.CurrentCulture = [cultureinfo]::InvariantCulture
$root = $PSScriptRoot
$bench = Join-Path $root 'Kinetix-Bench.ps1'
$template = Join-Path $root 'Kinetix-Report.html'
$labels = @('upstream','engine','full')
function Finish-Round($dir) {
  & $bench -Compare $labels -OutDir $dir
  $files = @(foreach ($label in $labels) {
    foreach ($suffix in 'frames','system') {
      $file = "$label-$suffix.csv"
      $bytes = [IO.File]::ReadAllBytes((Join-Path $dir $file))
      [pscustomobject]@{name=$file; data=[convert]::ToBase64String($bytes)}
    }
  })
  $json = ConvertTo-Json -InputObject $files -Compress
  $html = [IO.File]::ReadAllText($template)
  $auto = '<script>load(' + $json + '.map(f=>({name:f.name,text:async()=>new TextDecoder().decode(Uint8Array.from(atob(f.data),c=>c.charCodeAt(0)))})))</script>'
  $report = Join-Path $dir 'Round2-Report.html'
  [IO.File]::WriteAllText($report,$html.Replace('</body>',($auto + '</body>')))
  $zip = Join-Path $dir 'Kinetix-Results.zip'
  Compress-Archive -LiteralPath (@($files | ForEach-Object {Join-Path $dir $_.name}) + @($report,(Join-Path $dir 'comparison.csv'),(Join-Path $dir 'notes.txt'))) -DestinationPath $zip
  Write-Host "Results saved in $zip" -ForegroundColor Green
}
if ($SelfTest) {
  $dir = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
  New-Item -ItemType Directory $dir | Out-Null
  'SYNTHETIC FORMAT CHECK ONLY' | Set-Content "$dir/notes.txt"
  $i=0
  foreach ($label in $labels) {
    $col=@('FrameTime','CPUFrameTime','MsBetweenPresents')[$i]
    $i++
    @("ProcessID,SwapChainAddress,$col") + (@('123,0x123,20') * 990) + (@('123,0x123,40') * 9) + @('123,0x123,140') | Set-Content "$dir/$label-frames.csv"
    @('CpuPct,RamUsedGB,CommitFreeGB','55,8,6') | Set-Content "$dir/$label-system.csv"
  }
  Finish-Round $dir
  $data = @(Import-Csv "$dir/comparison.csv")
  if ($data.Count -ne 3) { throw 'Missing results' }
  foreach ($row in $data) {
    if ($row.Low1pct -ne '20' -or $row.Over33 -ne '10' -or $row.WorstMs -ne '140') { throw 'Invalid statistics' }
  }
  Expand-Archive "$dir/Kinetix-Results.zip" "$dir/check"
  if (@(Get-ChildItem "$dir/check").Count -ne 9 -or !([IO.File]::ReadAllText("$dir/check/Round2-Report.html").Contains('<script>load(['))) {throw 'Report test failed'}
  Write-Host 'Synthetic results and report passed'
  return
}
$pm = Join-Path $root 'PresentMon.exe'
if (!(Test-Path -LiteralPath $pm)) {
  Write-Host 'PresentMon console is needed for frame capture. No gameplay data is uploaded.'
  if ((Read-Host 'Download the official x64 console from GameTechDev/PresentMon now? Type Y') -ne 'Y') {throw 'Place PresentMon.exe beside this script, then run again.'}
  $release=Invoke-RestMethod -Uri 'https://api.github.com/repos/GameTechDev/PresentMon/releases/latest'
  $assets=@($release.assets | Where-Object { $_.name -match '^PresentMon[-_0-9.]*x64.exe$' -and $_.digest -match '^sha256:[a-f0-9]{64}$' })
  if ($assets.Count -ne 1) {throw 'No unique verified x64 console asset. Obtain the official console manually and name it PresentMon.exe.'}
  $asset=$assets[0]
  $tmp=Join-Path $root ([guid]::NewGuid().ToString()+'.download')
  Invoke-WebRequest -UseBasicParsing -Uri $asset.browser_download_url -OutFile $tmp
  if (('sha256:'+(Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash) -ne $asset.digest) {throw 'Download checksum mismatch'}
  Move-Item -LiteralPath $tmp -Destination $pm
}
$dir=Join-Path $root ('bench-' + (Get-Date -Format yyyyMMdd-HHmmss))
New-Item -ItemType Directory $dir | Out-Null
Write-Host 'Use AC power and Turbo. Close background programs. Keep the same 1920x1200 output, profile, render scale, effects, driver and frame settings. Disable FG on every build. Do not use preset buttons.'
$settings=Read-Host 'Enter profile, DLSS mode, FPS limit shown and route for your report'
"User settings and route: $settings" | Set-Content "$dir/notes.txt" -Encoding UTF8
foreach ($label in $labels) {
  $folder = Join-Path $root $label
  $exe = if ($label -eq 'full') {'Kinetix.exe'} else {'vodka-launcher.exe'}
  if (Get-Process -Name vodka -ErrorAction SilentlyContinue) {throw 'Close the running game before launching a new variant.'}
  Write-Host "Opening $label. Confirm the core is $folder\vodka.exe." -ForegroundColor Cyan
  Start-Process -FilePath (Join-Path $folder $exe) -WorkingDirectory $folder
  Write-Host 'Warm up once. Return to the same starting point. Confirm FG is OFF.'
  do {
    $answer=Read-Host 'Type READY then switch back to the game within 10 seconds'
    $game=@(Get-Process -Name vodka -ErrorAction SilentlyContinue)
    $ok=$answer -eq 'READY' -and $game.Count -eq 1 -and $game[0].Path -eq (Join-Path $folder 'vodka.exe')
    if (!$ok) { Write-Warning 'Expected one running vodka.exe from the correct folder. Check the game and its core path.' }
  } until ($ok)
  $gameId=$game[0].Id
  Write-Host 'Switch back now. Drive at the tone for 180 seconds.'
  Start-Sleep -Seconds 10
  if ($game[0].HasExited) {throw 'Game exited during countdown'}
  try { [console]::Beep(950,180) } catch {}
  & $bench -Label $label -PresentMon $pm -Seconds 180 -OutDir $dir
  try { [console]::Beep(550,500) } catch {}
  $observation=Read-Host 'Note visible freezes, visual changes, or route deviations'
  "$label | FG off confirmed by user | PID $gameId | $observation" | Add-Content "$dir/notes.txt" -Encoding UTF8
  Write-Host 'Close this game and launcher normally. The next step waits for the game to exit.'
  $game[0].WaitForExit()
}
Finish-Round $dir
Start-Process (Join-Path $dir 'Round2-Report.html')
Start-Process explorer.exe -ArgumentList ('/select,"'+(Join-Path $dir 'Kinetix-Results.zip')+'"')
