# Kinetix v1.01

**Windows x64 · HQ edition · Independent fork of VODKA 0.7.7**

Kinetix brings game setup, shader preparation and graphics presets into one Windows launcher. Choose a preset, prepare shaders and press **Play**. The launcher exits once the runner signals that it is ready.

[Choose your version](#choose-your-version) · [Installation](#installation) · [Features](#features) · [Presets](#presets) · [Troubleshooting](#troubleshooting)

## Choose your version

Kinetix **v1.00** is Original and **v1.01** is HQ. Both runners report the upstream version **0.7.7**. Pick one for a smaller download, or keep both to switch between sessions.

| Windows download | Choose this if… | 45 and 50 FPS presets | Max Visuals base cap |
|---|---|---|---|
| [Kinetix v1.01 · HQ ZIP](https://github.com/moh10101/Kinetix/releases/download/v1.01/Kinetix-HQ-Windows-x64.zip) | You prefer sharper detail at 1080p and have GPU headroom. | Quality | 45 FPS |
| [Kinetix v1.00 · Original ZIP](https://github.com/moh10101/Kinetix/releases/download/v1.00/Kinetix-Original-Windows-x64.zip) | You prefer the earlier settings or want to reduce GPU load. | Balanced | 30 FPS |

[Browse both GitHub Releases](https://github.com/moh10101/Kinetix/releases) for update notes, Windows downloads, corresponding source and SHA-256 checksums. Sign in with repository access. Choose the **Windows-x64.zip** asset for your edition. No compiler is needed.

### What changed in v1.01 (HQ)?

- **Picture quality.** Kinetix 45 and 50 use Quality upscaling. This renders more detail and can increase GPU load. For the original performance trade-off, select Balanced or use Original.
- **Max Visuals.** The Series X cap rises from 30 to 45 FPS. With 2× generation the display target rises from 60 to 90 FPS. Actual speed depends on the scene and hardware.
- **Shaders and memory.** On 16 GB systems, HQ can use six offline workers instead of four when memory permits. It leaves more room for Windows during startup, reduces cached texture data under GPU memory pressure and disables slow-frame tracing. Selecting a preset also turns off lazy pipeline creation, which can shift work to startup.
- **Both editions** keep the two 30 FPS options and close the launcher after the runner signals readiness. The remaining preset table and memory details below describe HQ.

### Switch versions or roll back

1. Extract the ZIPs into separate folders named `HQ` and `Original` under the same parent. Never mix their files.
2. Open `Kinetix.exe` in the folder for the edition you want to play.
3. Exit the game before switching. Check your data folder and reselect the desired preset. Both editions can share settings. Switching executables does not roll back settings or saves.

[v1.00 source](https://github.com/moh10101/Kinetix/releases/download/v1.00/Kinetix-Original-source.zip) · [v1.01 source](https://github.com/moh10101/Kinetix/releases/download/v1.01/Kinetix-HQ-source.zip)

## Installation

You need Windows x64, a compatible Direct3D 12 GPU and driver, WebView2 and your own compatible game installation. The game and proprietary runtimes are separate. Internet access may be needed during setup.

1. **Extract the whole ZIP.** Right-click the download, choose **Extract All** and use a new writable folder on an SSD, such as `C:\Games\Kinetix-HQ`. Keep the DLLs, `shader-replace` and both executables together.
2. **Open `Kinetix.exe`.** If prompted to **Locate core**, select the matching `KinetixCore.exe` in the same folder.
3. **Choose your game folder.** Select the directory containing `game_scarlett_master.exe`, or use **Choose file** if offered. If upgrading, verify the existing data folder under **Settings** before playing. Leave saves in place.
4. **Open System.** Check the detected GPU and install missing recommended components. On a laptop, plug in and verify the dedicated GPU is selected.
5. **Choose a preset on Play.** For a 1080p RTX laptop with 16 GB RAM, start with **Kinetix 45 · 2× FG**. Check available RAM and the VRAM estimate first.
6. **Prepare shaders.** In **Settings → Advanced**, select **Full** shader preparation. Open the arrow beside **Play** and choose **Prepare & play**. For a separate preparation pass, choose **Prepare shaders only** and wait for completion.
7. **On later launches**, open `Kinetix.exe` and press **Play**. Keep the shader cache between sessions.

### Why did the launcher close?

This is expected during **Play**. Kinetix waits for the runner’s startup signal, then exits to release the launcher and its WebView memory. The game continues independently. Shader-only preparation keeps the launcher open. If the runner exits before signalling readiness, check `launcher.log` for the startup error.

To change presets, exit the game and reopen **Kinetix.exe**. For supported adjustments during play, press **F10**.

## Features

- **Graphics controls.** Choose frame generation off, 2× or 3× and switch between DLSS and XeSS where supported. Adjust fullscreen or borderless mode, tearing and HDR controls for peak brightness, black level, brightness and HUD brightness.
- **Memory checks.** The Play page warns below 8 GiB of available system RAM. The VRAM bar estimates graphics memory use and cannot predict peak consumption in every scene.
- **Adaptive shader preparation.** On 16 GB systems, offline preparation can use up to six workers when both physical and commit headroom reach 10 GiB. Concurrency drops as memory tightens. The runner also reduces retained texture data as the GPU budget fills.
- **Launch behavior.** Windows starts the runner at High priority, never Realtime. The runner prefers a compatible dedicated GPU. Verify the selected adapter on hybrid laptops.
- **Preset recovery.** Kinetix snapshots graphics settings before applying a preset. Use **Restore graphics** to undo the last preset for that profile. This backup covers graphics settings only.
- **Input and monitoring.** Raw mouse, keyboard and controller support. Press **F9** for performance readings, **F10** for settings, **F11** to dismiss the performance advisor and **Alt + Enter** to switch display mode.

## Presets

| Preset | Profile | Base FPS cap | Frame generation | Display target |
|---|---|---:|---|---:|
| Kinetix 50 · Base | Series S | 50 | Off | 50 FPS |
| **Kinetix 45 · 2× FG** | **Series S** | **45** | **2×** | **90 FPS** |
| Best Quality + Locked 30 Base + Low RAM | Series S | 30 | 2× | 60 FPS |
| Pure 30 Base (No FG) | Series S | 30 | Off | 30 FPS |
| Max Visuals (Series X) | Series X | 45 | 2× | 90 FPS |

All five target 1080p with Quality upscaling, full textures and experimental High GI. Series S uses 85% draw scale and 70% crowd and traffic density. Max Visuals raises all three to 100% and can require more memory. Detected RTX adapters default to DLSS, with FSR selected on other GPUs. Features depend on hardware and installed runtimes.

**FPS values are targets.** Frame generation adds displayed frames. It cannot prevent slow base frames or guarantee a 30 FPS minimum. To measure rendering performance, use Kinetix 50 with FG off and compare two drives along the same busy route using F9.

## Troubleshooting

| Symptom | What to try |
|---|---|
| Missing core or shader files | Extract the complete player ZIP again into a fresh folder. Keep the launcher and runner from the same build. |
| Startup stops before the game opens | Check the game path, recommended components in System and `launcher.log`. |
| RAM warning or stuttering | Close memory-heavy apps, keep the Windows page file system-managed and try Series S. If GPU-limited, try Balanced upscaling. |
| Shaders compile again | Let preparation finish. Use **Clear Shader Cache** only to troubleshoot suspected cache issues, then prepare again. |
| Wrong GPU | Set `KinetixCore.exe` to **High performance** in Windows graphics settings and verify the adapter after restarting. |

## Updates and saves

The upstream self-updater is disabled. Extract each update into a new folder and retain the previous installation until you verify the new one. Kinetix retains the existing Windows data location and uses `kinetix-config.json` for launcher preferences. It can import prior launcher settings on first run. Game settings remain shared in the selected data folder. Verify the path for older portable installations. Never delete saves to troubleshoot an update.

## Source, credits and license

Kinetix is an independent community fork of [VODKA](https://github.com/skuza-oss/vodka) 0.7.7 by skuza and contributors. GPL-3.0-or-later applies to the fork, subject to the upstream third-party notices. See `UPSTREAM.md`, `CHANGELOG.md`, `LICENSE` and the bundled notices in the [matching source artifact](https://github.com/moh10101/Kinetix/releases/download/v1.01/Kinetix-HQ-source.zip).

Release titles use **Kinetix v1.00**, **Kinetix v1.01**, **Kinetix v1.02** and so on. Increment the two-digit suffix for each new build, including v1.09 to v1.10. Track the upstream version separately.

Maintainers can run the [Windows build workflow](https://github.com/moh10101/Kinetix/actions/workflows/kinetix.yml) to reconstruct the source snapshot, apply the [HQ patch](patches/hq.patch), test the frontend and build a matched launcher and runner. Before redistribution, test startup, shader preparation and gameplay on Windows. Supply corresponding source with the binaries and exclude game files, saves, personal settings, caches and proprietary runtime downloads.
