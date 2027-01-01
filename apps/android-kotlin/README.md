# Pocket, native Kotlin (reference build)

Jetpack Compose (foundation only, no Material), spec in `design/pocket-spec.md`.

**Status:** built and tested by `.github/workflows/android-kotlin.yml`, which also launches the app on
an emulator and saves screenshots.

## Build

Needs JDK 17+ and an Android SDK with platform 37.1 and build tools 36.

    ./gradlew :core:test
    ./gradlew :app:assembleRelease     # app/build/outputs/apk/release/
    ./gradlew :app:bundleRelease       # for bundletool download size

Versions: Gradle 9.9.4, AGP 9.5.0, Kotlin 2.4.21, Compose BOM 2026.12.00,
activity-compose 1.13.0.

## Sizes and timings

From CI, 2027-01-01, arm64 release:

| measure | bytes |
|---|---|
| signed release APK | 1,678,877 |
| download size (`bundletool get-size total`) | 837,388 |

Installed size, start time, memory and scrolling need a physical phone and are not measured yet.
The emulator run only checks behaviour: totals, add, and swipe to delete.

Gaps from the spec: none known. The launcher icon is the system default.
