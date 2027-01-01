# Pocket, Flutter

Flutter widgets only (no Material or Cupertino library, no packages), Android and iOS from one Dart
codebase. Spec in `design/pocket-spec.md`.

**Status:** built and tested by `.github/workflows/flutter.yml`, which also launches the app on an
Android emulator and an iOS simulator and saves screenshots.

## Build

Needs Flutter 3.50.4, plus JDK 17+ and an Android SDK, or Xcode for iOS.

    flutter test
    flutter build apk --release --target-platform android-arm64 --obfuscate --split-debug-info=build/symbols
    flutter build appbundle --release --target-platform android-arm64 --obfuscate --split-debug-info=build/symbols
    flutter build ios --release --no-codesign --obfuscate --split-debug-info=build/symbols

Versions: Flutter 3.50.4, Dart 3.14.4, Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, NDK 28.2.

## Sizes

Android, measured 2027-01-01 (arm64 release):

| | bytes |
|---|---|
| download size (`bundletool get-size total`) | 6,649,805 |
| signed APK (native libraries stored uncompressed) | 14,262,677 |
| of which `libflutter.so` (the engine) | 11,346,608 |
| of which `libapp.so` (the app's Dart code) | 2,229,208 |

iOS, from the CI build (arm64 release, unsigned):

| | bytes |
|---|---|
| `Runner.app` on disk | 12,981,174 |
| zipped as an IPA | 5,601,679 |

Timings need a real phone and are not measured.

## Hand-built

Everything visual (rows, chips, keypad, sheet, swipe to delete, chart), the keypad logic and the
date and money formatting. The private files directory and the `POCKET_READY` marker use a small
method channel (`MainActivity.kt`, `AppDelegate.swift`) instead of a package. About 1,270 lines.

## Gaps from the spec

- The iOS size is from an unsigned build, not an App Thinning report, which needs a signing identity.
- The app is locked to portrait.
