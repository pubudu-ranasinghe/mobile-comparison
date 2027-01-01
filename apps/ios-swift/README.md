# Pocket for iOS (Swift, SwiftUI)

The iOS reference build of [the shared spec](../../design/pocket-spec.md). No dependencies.

## Build

On a Mac with Xcode 26 and [XcodeGen](https://github.com/yonaskolb/XcodeGen):

    cd apps/ios-swift
    xcodegen generate
    open Pocket.xcodeproj

To run on an iPhone, pick your team under Signing & Capabilities and use the Release
configuration for measurements. Minimum iOS 17.4.

GitHub Actions (`.github/workflows/ios-swift.yml`) checks the seed values, archives an
unsigned arm64 release, reports sizes, and runs a UI test in light and dark mode.

The Foundation-only logic can also be checked on Linux:

    swiftc Pocket/Core.swift Checks/main.swift -o /tmp/check && /tmp/check

## Measured

From GitHub Actions on `macos-26`: Xcode 26.6, Swift 6.3.3, arm64 release, unsigned.

| metric | value |
|---|---|
| App bundle (sum of file bytes) | 278,632 bytes |
| Executable | 277,744 bytes |
| Compressed IPA (unsigned, zip -9) | 90,961 bytes |
| Clean release build | 27 to 32 s |
| App code | about 640 lines of Swift |

Start time, memory and scrolling need a physical iPhone and have not been measured.

## Gaps from the spec

- The CI IPA is unsigned, so its size is not the App Thinning download size. That report
  needs an Apple Developer signing identity.
- iOS has no system back button. The sheet closes on a scrim tap or the VoiceOver escape
  gesture.
