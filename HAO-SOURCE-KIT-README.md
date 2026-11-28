# HAO Source Kit for Intel Mac

This package combines the public source repositories:

- `Upstream/hao-patcher` — HAO patcher source, scripts, pipeline, and documentation.
- `Upstream/hao-assets` — the official assets repository as it exists when this kit is built.

It also includes `Check-HAO-Release.command`, which checks whether the required official release payload is actually present.

## Important: this is not a bootable USB installer

The public HAO assets repository currently has no published release payload. The required files include `hao`, `hao-RELEASE.tar`, `release.json`, and `SHA256SUMS`. Source code alone cannot recreate all release artifacts; upstream documents additional build requirements and non-reproducible harvested cache files.

This package deliberately does not create fake release files, download an unverified binary, or erase a USB drive. When the HAO developers publish a complete verified release, use their official install and verification instructions.

## Use

1. Open the DMG and copy **HAO Source Kit** to your Mac.
2. Open `README.md` for the project documentation.
3. Double-click `Check-HAO-Release.command` to see whether the official release payload is included.
4. Read `Upstream/hao-patcher/docs/install.md` and `docs/verify.md` before attempting any installation.

## Hardware and safety

The upstream project documents an Apple-silicon build environment for rebuilding release artifacts, while the target hardware currently documented is a specific 2012 13-inch Intel MacBook Pro (MacBookPro9,2). Other Intel Macs are untested. HAO is experimental and its install process can erase the target Mac's internal disk and reduce security protections. Use only a dedicated test machine with a complete backup.

Upstream repositories:
- https://github.com/lythka/hao-patcher
- https://github.com/lythka/hao-assets
