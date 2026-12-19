# Run in PowerShell with the game open and frame generation off. See README.md.
param(
  [ValidatePattern('^[a-zA-Z0-9_-]+$')][string]$Label, [string]$PresentMon,
  [string]$ProcessName = 'vodka.exe', [ValidateRange(1,3600)][int]$Seconds = 180,
  [string[]]$Compare, [string]$OutDir = "$PSScriptRoot\bench", [switch]$SelfTest
)
$ErrorActionPreference = 'Stop'
function Get-Stats($csv) {
  $rows = @(Import-Csv -LiteralPath $csv)
  if (!$rows.Count) { throw "Empty CSV $csv" }
  $headers = $rows[0].PSObject.Properties.Name
  $col = @('MsBetweenPresents','FrameTime','CPUFrameTime') | Where-Object { $_ -in $headers } | Select-Object -First 1
  if (!$col) { throw "No supported frame time in $csv" }
  foreach ($key in 'ProcessID','SwapChainAddress') {
    if ($key -in $headers -and @($rows | Group-Object -Property $key).Count -gt 1) { throw "Multiple $key values in $csv. Separate streams before analysis." }
  }
  $ft = @($rows | ForEach-Object {
    $x = 0.0
    if ([double]::TryParse($_.$col,[Globalization.NumberStyles]::Float,[cultureinfo]::InvariantCulture,[ref]$x) -and $x -gt 0 -and ![double]::IsInfinity($x)) { $x }
  })
  $n = $ft.Count
  if ($n -lt 100) { throw "Fewer than 100 usable frames in $csv" }
  $sorted = @($ft | Sort-Object -Descending)
  function LowAvg($frac) {
    $k = [int][math]::Ceiling($n*$frac)
    1000 / (($sorted | Select-Object -First $k | Measure-Object -Average).Average)
  }
  $pct = { param($p) $sorted[$n - [int][math]::Ceiling($n*$p)] }
  $low = LowAvg 0.01
  $late = @($ft | Where-Object { $_ -gt (1000/30) }).Count
  $totalMs = ($ft | Measure-Object -Sum).Sum
  [pscustomobject]@{
    Frames=$n; DurationSec=[math]::Round($totalMs/1000,2)
    AvgFPS=[math]::Round(1000*$n/$totalMs,2); MinFPS=[math]::Round(1000/$sorted[0],2)
    Low1pct=[math]::Round($low,3); MeetsLow30=($low -ge 30); Low01pct=[math]::Round((LowAvg 0.001),3)
    P50ms=(& $pct 0.5); P95ms=(& $pct 0.95); P99ms=(& $pct 0.99)
    Over25=@($ft|Where-Object {$_ -gt 25}).Count; Over33=$late; LatePct=[math]::Round(100*$late/$n,3)
    Over50=@($ft|Where-Object {$_ -gt 50}).Count; Over100=@($ft|Where-Object {$_ -gt 100}).Count
    WorstMs=$sorted[0]
  }
}
if ($SelfTest) {
  $test = Join-Path $OutDir ([guid]::NewGuid().ToString())
  New-Item -ItemType Directory -Force $test | Out-Null
  foreach ($name in 'upstream','engine','full') {
    $data = @('FrameTime') + (@('20') * 990) + (@('40') * 9) + @('140')
    $data | Set-Content "$test/$name-frames.csv"
    @('CpuPct,RamUsedGB','55,8') | Set-Content "$test/$name-system.csv"
  }
  & $PSCommandPath -Compare upstream,engine,full -OutDir $test
  $r = @(Import-Csv "$test/comparison.csv")
  if ($r.Count -ne 3 -or $r[0].Low1pct -ne '20' -or $r[0].Over33 -ne '10' -or $r[0].P99ms -ne '20' -or $r[0].WorstMs -ne '140') { throw 'Synthetic comparison failed' }
  return
}
New-Item -ItemType Directory -Force $OutDir | Out-Null
$OutDir = (Resolve-Path $OutDir).Path
if ($Compare) {
  $res = foreach ($l in $Compare) {
    if ($l -notmatch '^[a-zA-Z0-9_-]+$') { throw 'Invalid label' }
    $s = Get-Stats "$OutDir/$l-frames.csv"
    $sys = @(Import-Csv "$OutDir/$l-system.csv")
    if (!$sys.Count) { throw "No system data for $l" }
    $s | Add-Member -NotePropertyName Label -NotePropertyValue $l
    $s | Add-Member -NotePropertyName PeakRAMUsedGB -NotePropertyValue (($sys|Measure-Object RamUsedGB -Maximum).Maximum)
    $s | Add-Member -NotePropertyName PeakCPUPct -NotePropertyValue (($sys|Measure-Object CpuPct -Maximum).Maximum)
    $s
  }
  $res | Format-Table Label,DurationSec,AvgFPS,MinFPS,Low1pct,Over33,LatePct,WorstMs -AutoSize
  $dest = "$OutDir/comparison.csv"
  if (Test-Path $dest) { $dest = "$OutDir/comparison-$([guid]::NewGuid()).csv" }
  $res | Export-Csv $dest -NoTypeInformation
  Write-Host "Saved $dest"
  return
}
if (!$Label -or !(Test-Path -LiteralPath $PresentMon -PathType Leaf)) { throw 'Supply -Label and -PresentMon' }
$frames = "$OutDir/$Label-frames.csv"
$system = "$OutDir/$Label-system.csv"
if ((Test-Path $frames) -or (Test-Path $system)) { throw 'Capture already exists. Choose a fresh label or output directory.' }
$game = @(Get-Process -Name ([IO.Path]::GetFileNameWithoutExtension($ProcessName)))
if ($game.Count -ne 1) { throw 'Open exactly one game process before capture.' }
$total = (Get-CimInstance Win32_OperatingSystem).TotalVisibleMemorySize / 1MB
Write-Host "Capturing $Seconds seconds. Begin the route."
$pm = Start-Process -FilePath $PresentMon -PassThru -WindowStyle Hidden -ArgumentList @(
  '--process_id',$game[0].Id,'--output_file',("`"$frames`""),'--timed',$Seconds,'--terminate_after_timed','--no_console_stats')
$timer = [Diagnostics.Stopwatch]::StartNew()
$sys = while (!$pm.HasExited -and $timer.Elapsed.TotalSeconds -lt ($Seconds + 10)) {
  $cpu = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'"
  $mem = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory
  if (!$mem -or !$cpu) { throw 'Windows performance counters unavailable.' }
  [pscustomobject]@{ T=[math]::Round($timer.Elapsed.TotalSeconds,2); CpuPct=$cpu.PercentProcessorTime
    RamUsedGB=[math]::Round($total-$mem.AvailableMBytes/1024,2)
    CommitFreeGB=[math]::Round(([double]$mem.CommitLimit-$mem.CommittedBytes)/1GB,2) }
  if ($pm.WaitForExit(1000)) { break }
}
if (!$pm.WaitForExit(5000) -or $pm.ExitCode -ne 0 -or !(Test-Path $frames) -or !$sys) { throw 'PresentMon capture failed. Check permissions, process and console version.' }
$stats = Get-Stats $frames
if ($stats.DurationSec -lt $Seconds * 0.95) { throw 'Short capture. Repeat with a new label.' }
$sys | Export-Csv $system -NoTypeInformation
$stats | Format-List
