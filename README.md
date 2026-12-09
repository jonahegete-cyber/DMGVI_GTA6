# DMGVI_GTA6

DMGVI_GTA6 is an experimental, community-built macOS launcher prototype for Windows game executables.

## Current status: 0.2.0 Early Access

- Phase 1 Swift package: 42 tests passed on a GitHub-hosted macOS runner.
- Minimal SwiftUI launcher with Windows executable selection.
- Launch integration delegates to an already-installed Wine executable.
- GitHub Actions builds the macOS app bundle, packages and verifies a DMG, and publishes a prerelease.

## Important limitat
DMGVI_GTA6 does **not** implement DirectX 12-to-Metal translation and does not bundle Wine, DXVK, VKD3D-Proton, game files, drivers, or proprietary assets. Selecting an EXE does not establish compatibility. Wine alone is not a complete graphics stack. GTA VI compatibility is unverified and is not promised.

The first DMG is an experimental prerelease and is not notarized by Apple. macOS may warn before opening it. Developer ID signing and notarization require the publisher's Apple developer credentials.

## Build and test

On macOS 13 or later with Xcode Command Line Tools:

```sh
swift test
swift build -c release
```

The launcher app and DMG are built by the GitHub Actions workflow.

## Legal

 
 DMGVI_GTA6 is not affiliated with or endorsed by Rockstar Games or Take-Two Interactive. It contains no copyrighted game content and does not bypass DRM. Users must provide games they are legally entitled to use and comply with each game's terms and applicable laws.
