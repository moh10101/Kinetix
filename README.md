# Kinetix

Community Windows x64 launcher and runner based on VODKA 0.7.7 by skuza. Modified 17 December 2026. Kinetix is an independent fork. Original credits, contributor acknowledgments and license information are preserved in UPSTREAM.md, CHANGELOG.md, LICENSE and third-party notices.

## Players

Use the **Kinetix-Windows-x64.zip** binary release when available. Extract everything and open **Kinetix.exe**. Follow START-HERE.txt. A source archive does not include executables.

| Play preset | Base cap | Frame generation | Upscaler |
|---|---:|---|---|
| Kinetix 50 | 50 | Off | Balanced |
| Kinetix 45 | 45 | 2x, 90 displayed FPS target | Balanced |
| Best Quality | 30 | 2x | Quality |
| Pure 30 | 30 | Off | Quality |
| Max Visuals | 30 | 2x | Quality, Series X |

The two higher caps are experimental. Test a warm-cache route with frame generation off first. Compare the F9 and F11 overlays, 1% lows and frame times. More than 33.33 ms per base frame misses the 30 FPS target. No minimum frame rate is guaranteed. High GI is experimental. DLSS is selected for detected RTX adapters, with FSR for other GPUs. Hardware and installed runtimes determine available options. The runner prefers a compatible discrete GPU and checks device identity. Integrated graphics may be selected if no compatible dedicated adapter is available. The 8 GiB RAM warning and VRAM estimate are advisory.

Kinetix keeps the existing Windows data location and uses a separate kinetix-config.json for launcher preferences. It can read prior launcher settings on first run. The game still uses shared settings in the chosen data folder. Check the data path for older portable installations. Use Restore graphics to revert the last preset for that profile. The upstream self-updater is disabled. Use a matching Kinetix launcher and runner together.

## Maintainers

Run the manual Kinetix Windows workflow in GitHub Actions or double-click Build-Kinetix.cmd on the build PC. The latter requires Windows x64, Rust via rustup with the pinned MSVC toolchain, Visual Studio C++ x64 build tools, Windows SDK with x64 DXC, Node 24 and pnpm 11. The build downloads locked dependencies, checks the frontend, builds the two Rust programs and verifies matching build IDs and shader outputs. Find the ZIP under dist in a new build-specific directory. Users only need the resulting binary ZIP.

Before publishing, verify both executables start on Windows, run the shader preparation and game tests, and publish the exact corresponding source with the binaries. Do not distribute game files, saves, personal settings, caches or proprietary runtime downloads. GPL-3.0-or-later applies to the fork, subject to the upstream third-party notices.
