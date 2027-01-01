# Pocket, Blood, Android

Status: a minimal tap counter, not yet the Pocket spec. With Blood 0.0.30 it builds to a
1.27 MB signed arm64 APK and, on an x86_64 emulator with arm64 translation, launches, draws
text and a button, and responds to a tap. Not yet run on a phone, so there are no timings.

Build: the `android-blood` workflow, or `ANDROID_HOME=... ANDROID_NDK_HOME=... ./build.sh`
on Linux x86-64 with Blood 0.0.30 installed. The workflow publishes emulator screenshots to
the `android-blood-shots` branch.

Hand-built so far: APK manifest, packaging and signing (`build.sh`), copying Blood's C host
into the app, the four exported functions the host calls, the page background and the
status bar padding.

Gaps seen with the zero-Java NativeActivity host:
- The window is cleared to black, so the app paints its own background.
- It draws under the system bars and this app gets no insets; the top padding is fixed.
- Status bar icons stay white on the light page.
- Blood's Java `BloodView` host documents insets and fling handling and is likely what
  Pocket needs.
