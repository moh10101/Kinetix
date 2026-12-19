# Changelog

## v1.00
- Clean rebuild: upstream VODKA 0.8.1 (pinned da4549a) plus Kinetix changes split into patches/engine.patch and patches/launcher.patch.
- CI builds three variants (upstream, engine, full) so regressions can be bisected with scripts/Kinetix-Bench.ps1.
- No performance claims: none measured yet.
- Added tools/Kinetix-Report.html: offline benchmark comparison report (logic checked with synthetic data only; no real results exist yet).
