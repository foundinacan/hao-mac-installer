# HAO Source Kit (Intel Mac)

This repository builds a macOS DMG and ZIP containing the public source from the official HAO repositories. It fetches the upstream repositories at build time and packages them together.

**This is a source kit, not a bootable HAO USB installer.** The official assets repository does not currently publish the required release payload. The package includes a checker and does not invent missing binaries or erase drives.

## Build on GitHub

Open **Actions → Build HAO Source Kit for Intel Mac → Run workflow**. The workflow fetches both official upstream repositories, assembles the kit, and uploads a DMG and ZIP artifact.

No Homebrew is needed on your Mac; the package is built on GitHub's macOS runner.

## Contents

- `Upstream/hao-patcher` — official patcher source and documentation.
- `Upstream/hao-assets` — official assets repository snapshot.
- `Check-HAO-Release.command` — checks for required release payload files.
- `README.md` — instructions and safety notes.

Read `HAO-SOURCE-KIT-README.md` for details and limitations.

Upstream: https://github.com/lythka/hao-patcher and https://github.com/lythka/hao-assets
