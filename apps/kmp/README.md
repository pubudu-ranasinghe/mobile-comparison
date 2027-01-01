# Pocket: Kotlin Multiplatform

Pocket from [the shared spec](../../design/pocket-spec.md) with one Kotlin codebase, including
the UI (Compose Multiplatform), for Android and iOS.

- `shared/`: the app. `commonMain` is nearly all of it; `androidMain` and `iosMain` hold file
  storage, the clock and system back.
- `androidApp/`: the Android activity and packaging.
- `iosApp/`: a small SwiftUI host. The Xcode project is generated with XcodeGen.

## Build

    ./gradlew :shared:testAndroidHostTest :androidApp:assembleRelease   # Android, needs JDK 21 and the Android SDK
    (cd iosApp && xcodegen) && open iosApp/PocketKMP.xcodeproj          # iOS, needs macOS and Xcode

CI: `.github/workflows/kmp.yml` builds both and reports sizes. The release APK is signed with
the debug key so it can be installed for measuring.

## Versions

Kotlin 2.5.0, Compose Multiplatform 1.13.0, AGP 9.4.1, Gradle 9.9.4, kotlinx.serialization
1.13.0. Foundation only, no Material library. minSdk 28, iOS 17.4, arm64 only.

## Sizes

Android release APK: 1,675,717 bytes, 837,165 with gzip -9 (built in the cloud, 2027-01-01).
iOS: see the latest CI run.

No speed numbers yet: they need physical phones.

## Gaps from the spec

- The chart labels, list and sheet are Compose on both platforms, so iOS does not use native
  controls.
- The iOS download size reported by CI is an unsigned, unthinned IPA, not the App Thinning
  report.
