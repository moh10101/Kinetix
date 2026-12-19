# Kinetix Windows comparison

The handoff uses v1.00 as a project label. The three test variants compare VODKA 0.8.1 at da4549a with the split Kinetix v1.17 patches. These are benchmark builds. The Windows shader-pack fingerprint is aligned on all three for the same runner. The upstream runtime has no engine changes.

## On Windows

Use three separate portable folders to avoid installer collisions. Extract each Windows-x64.zip completely. Open vodka-launcher.exe for upstream and engine, or Kinetix.exe for full. Each runs vodka.exe. Confirm the core path in each launcher points to that folder before playing. Keep existing saves and caches. Use the same game copy, runtimes, GPU, power mode, driver, console profile, 1920x1200 output, render scale, graphics settings, V-Sync and frame limit. Disable Frame Generation for each measurement. Avoid the Kinetix preset buttons during comparison because they change the frame limit. Warm each build with one unrecorded pass.

Put Kinetix-Bench.ps1 and Kinetix-Report.html in one folder. Obtain the official PresentMon console executable from https://github.com/GameTechDev/PresentMon/releases. Open PowerShell in the benchmark folder. Use the actual executable path on your PC. Run the matching command only when that variant is open at the same starting point. Return to the game immediately and drive the same three-minute route. Close the game between variants.

```powershell
.\Kinetix-Bench.ps1 -Label upstream -PresentMon C:\Tools\PresentMon.exe
.\Kinetix-Bench.ps1 -Label engine -PresentMon C:\Tools\PresentMon.exe
.\Kinetix-Bench.ps1 -Label full -PresentMon C:\Tools\PresentMon.exe
.\Kinetix-Bench.ps1 -Compare upstream,engine,full
```

Repeat with a fresh -OutDir for each set, reversing order to check heat effects. Drop the six CSVs from bench into the offline report. Compare duration and the fraction of frames over 33.33 ms along with the 1% low. The low is 1000 divided by the mean duration of the slowest 1% of frames. A passing low alone does not establish smooth gameplay. Keep failed or mixed-stream captures separate. System memory and CPU counters are machine-wide.

GitHub Actions runs the comparison workflow on main when the comparison workflow or patches change. The workflow also supports manual runs. No tag or release is created.
