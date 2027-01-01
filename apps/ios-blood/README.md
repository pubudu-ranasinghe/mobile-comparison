# Pocket, Blood on iOS

The Android app's logic and UI (`../android-blood`), hosted by Blood 0.0.30's UIKit view
controller and Metal renderer. `main.blood` is a copy of the Android one with an iOS entry
point; `core/` is copied from the Android app at build time.

## Build

Run the `ios-blood` workflow by hand, or on a Mac with Xcode and Blood 0.0.30:

    ./build.sh             # simulator and unsigned device builds
    ./simulator-check.sh   # launch and drive the simulator build (needs Maestro)

## Sizes (2027-01-01, unsigned arm64, before App Store processing)

| | bytes |
|---|---|
| Executable | 1,356,904 |
| `Pocket.app` files | 1,357,668 |
| Zipped as an IPA | 687,290 |

## Checked

On a simulator on a GitHub macOS runner: it launches, logs `POCKET_READY`, and the screens in
light and dark mode show the expected content and totals.

## Not checked

- Scrolling, the add sheet, save, swipe delete, relaunch and long-press reseed on screen. The
  Maestro flow ran through without errors, but its screenshots were not collected. A fix for
  that is in `simulator-check.sh` and has not run.
- Anything on a physical iPhone, including performance.

## Host changes

`host/blood-ios.patch` changes Blood's `BloodViewController.m`: a mostly vertical drag on a
draggable row scrolls the list, and the view fills the screen so the app handles safe areas.

## Gaps

- The same as Android: no new-row fade or slide-up on delete, screen reader not wired.
- Dark mode and safe areas are read once at launch.
