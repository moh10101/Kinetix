# Kinetix v1.04

**Windows x64 · Independent fork of VODKA 0.7.7**

Kinetix brings game setup, shader preparation and graphics presets into one Windows launcher. Choose a preset, prepare shaders and press **Play**. The launcher exits once the runner signals that it is ready.

[Download Windows ZIP](https://github.com/moh10101/Kinetix/releases/download/v1.04/Kinetix-v1.04-Windows-x64.zip) · [Installation](#installation) · [Features](#features) · [Presets](#presets) · [Troubleshooting](#troubleshooting)

## One Windows download

**[Download Kinetix v1.04 for Windows x64](https://github.com/moh10101/Kinetix/releases/download/v1.04/Kinetix-v1.04-Windows-x64.zip)** · [Release notes and checksums](https://github.com/moh10101/Kinetix/releases/tag/v1.04)

**Upgrading from v1.00–v1.03?** Extract the complete Windows ZIP into a new folder. Under Settings → Folders, verify that Kinetix core points to the new KinetixCore.exe. Keep your game and data directories. This release fixes the false shader mismatch across all presets. Keep the matching shader-replace folder beside the executables. No cache reset is required.

Every preset supports both **Balanced** and **Quality**. GPU selection applies to the whole app, including shader preparation and gameplay. The Windows sidebar shows v1.04. The runner still reports upstream 0.7.7.

### Choose your graphics adapter

1. Open **System → Graphics adapter**. Select Auto or a listed GPU. On a hybrid laptop choose the dedicated GPU by name, for example NVIDIA GeForce RTX 5070 Ti Laptop GPU.
2. Check the displayed VRAM and recommended runtimes. Your selection saves automatically. If the adapter is absent, restart Kinetix after making it available in Windows or choose Auto. A manual selection prevents silent fallback to another GPU.
3. Open **Play → Graphics mode**, choose Balanced for lower GPU load or Quality for more detail, then select any preset. Reapply your preset after switching GPU brands to refresh the upscaler and frame generator.
4. To confirm the actual device after starting the game, use **Logs → Open Logs Folder** and look for the latest gameplay entry containing `host device: selected hardware adapter`. Auto may skip incompatible devices.

**Already downloaded v1.00 or v1.01?** Close the frozen launcher with Alt+F4. If necessary, press Ctrl+Shift+Esc and end Kinetix.exe in Task Manager. Download v1.04 and extract it into a fresh folder. Launch the new Kinetix.exe directly and replace any old shortcuts. The old ZIPs and version picker do not update automatically. Keep your game data and saves in place.

## Installation

You need Windows x64, a compatible Direct3D 12 GPU and driver, WebView2 and your own compatible game installation. The game and proprietary runtimes are separate. Internet access may be needed during setup.

1. **Extract the whole ZIP.** Right-click the download, choose **Extract All** and use a new writable folder on an SSD, such as `C:\Games\Kinetix-v1.04`. Keep the DLLs, `shader-replace` and both executables together.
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
| Kinetix 30 · 2× FG | Series S | 30 | 2× | 60 FPS |
| Pure 30 Base (No FG) | Series S | 30 | Off | 30 FPS |
| Max Visuals | Series X | 30 Balanced / 45 Quality | 2× | 60 / 90 FPS |

All five target 1080p with your selected upscaling mode, full textures and experimental High GI. Series S uses 85% draw scale and 70% crowd and traffic density. Max Visuals raises all three to 100% and can require more memory. Detected RTX adapters default to DLSS, with FSR selected on other GPUs. Features depend on hardware and installed runtimes.

**FPS values are targets.** Frame generation adds displayed frames. It cannot prevent slow base frames or guarantee a 30 FPS minimum. To measure rendering performance, use Kinetix 50 with FG off and compare two drives along the same busy route using F9.

## Troubleshooting

| Symptom | What to try |
|---|---|
| Missing core or shader files | Extract the complete player ZIP again into a fresh folder. Keep the launcher and runner from the same build. |
| Startup stops before the game opens | Check the game path, recommended components in System and `launcher.log`. |
| RAM warning or stuttering | Close memory-heavy apps, keep the Windows page file system-managed and try Series S. If GPU-limited, try Balanced upscaling. |
| Shaders compile again | Let preparation finish. Use **Clear Shader Cache** only to troubleshoot suspected cache issues, then prepare again. |
| Wrong GPU | Open **System → Graphics adapter** and select the GPU by name. Reapply the preset and check the recommended runtimes. |

## Updates and saves

The upstream self-updater is disabled. Extract each update into a new folder and retain the previous installation until you verify the new one. Kinetix retains the existing Windows data location and uses `kinetix-config.json` for launcher preferences. It can import prior launcher settings on first run. Game settings remain shared in the selected data folder. Verify the path for older portable installations. Never delete saves to troubleshoot an update.

## Source, credits and license

Kinetix is an independent community fork of [VODKA](https://github.com/skuza-oss/vodka) 0.7.7 by skuza and contributors. GPL-3.0-or-later applies to the fork, subject to the upstream third-party notices. See `UPSTREAM.md`, `CHANGELOG.md`, `LICENSE` and the bundled notices in the [matching source artifact](https://github.com/moh10101/Kinetix/releases/download/v1.04/Kinetix-v1.04-source.zip).

Release titles use **Kinetix v1.00**, **Kinetix v1.01**, **Kinetix v1.02**, **Kinetix v1.03**, **Kinetix v1.04** and so on. Increment the two-digit suffix for each new build, including v1.09 to v1.10. Track the upstream version separately.

Maintainers can run the [Windows build workflow](https://github.com/moh10101/Kinetix/actions/workflows/kinetix.yml) to reconstruct the source snapshot, apply the [performance](patches/hq.patch), [startup](patches/startup-102.patch), [GPU](patches/gpu-103.patch) and [graphics mode](patches/unified-103.patch) and [shader verification](patches/shader-104.patch) patches, test the frontend and build a matched launcher and runner. Before redistribution, test startup, shader preparation and gameplay on Windows. Supply corresponding source with the binaries and exclude game files, saves, personal settings, caches and proprietary runtime downloads.
