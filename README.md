# HAO Mac Installer (Intel)

A small native macOS GUI launcher for the official [lythka/hao-patcher](https://github.com/lythka/hao-patcher) installer.

## What this project does

- Builds an Intel (x86_64) macOS app and DMG.
- Checks the official lythka/hao-assets GitHub Releases API at runtime.
- Finds the official hao release asset dynamically instead of hard-coding a stale release URL.
- Opens Terminal to run the official release script only after a published asset is found.
- If the release or asset is missing, explains the 404 and opens the official releases page. It does not substitute unverified downloads.

**Important:** this is a launcher, not a copy of the HAO operating system image or the upstream build assets. It cannot recreate files that the HAO developers have not published. The upstream assets repository currently has no published releases, so the launcher will report that clearly until the developers publish the required release files.

## Build

Requires a Mac with Xcode Command Line Tools:

    ./build-dmg.sh

Output: build/HAO-USB-Installer-Intel.dmg.

No Homebrew is needed.

## Build automatically on GitHub

Open **Actions → Build Intel Mac DMG → Run workflow**. The workflow compiles the Intel app on a GitHub-hosted macOS runner and uploads the DMG as an Actions artifact.

Every push affecting the app or build script also runs the build.

## Safety

HAO is experimental developer-preview software. The official process erases the selected USB drive. Installing HAO later overwrites the target Mac's internal disk and uses reduced macOS security protections. Use a dedicated test Mac and maintain a backup. Read the upstream project's current README and install guide before proceeding.

- [Upstream project](https://github.com/lythka/hao-patcher)
- [Official release assets](https://github.com/lythka/hao-assets/releases)
- [Upstream install guide](https://github.com/lythka/hao-patcher/blob/main/docs/install.md)
