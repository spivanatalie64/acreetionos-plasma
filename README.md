# AcreetionOS Plasma Edition

KDE Plasma Desktop Community Edition.

> Self-contained archiso profile. Builds standalone from standard Arch mirrors.

## Build

```bash
git clone https://github.com/spivanatalie64/acreetionos-plasma.git
cd acreetionos-plasma
./build.sh
```

ISO lands in `./ISO/`. CI builds weekly and on push, then publishes a GitHub
release with the ISO asset.

`build.sh` is the single build entry point (it cleans the workspace, builds
the calamares-config package, and runs `mkarchiso` itself — there are no
separate `refresh.sh`/`mkarchiso.sh` wrappers). It exits non-zero on any
failure and only succeeds when an ISO exists. Common options:

```bash
./build.sh --help            # all flags
./build.sh --dry-run         # print the build plan, execute nothing
./build.sh --no-clean        # reuse ./work (faster dev builds)
./build.sh -o /srv/isos      # output dir (or OUTPUT_DIR=...)
```

mkarchiso needs root: run under `sudo` (passwordless) or in a privileged
container, as CI does.

## Layout

| Path | Purpose |
|------|---------|
| `profiledef.sh` | Edition metadata |
| `packages.x86_64` | Static package list |
| `pacman.conf` | Standard Arch mirrors |
| `airootfs/` | Live-environment overlay (DM, configs) |
| `.github/workflows/` | CI: ISO build + lint + release |

## Community

- **Discord:** AcreetionOS Community Server
- **Issues:** https://github.com/spivanatalie64/acreetionos-plasma/issues
- **Website:** https://acreetionos.org
