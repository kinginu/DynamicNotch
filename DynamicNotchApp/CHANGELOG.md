# Changelog

All notable changes to the DynamicNotch app are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/). Detailed engineering notes (in Japanese) are in [BUILD-LOG.md](BUILD-LOG.md).

## [1.2.1] — 2026-12-20

### Changed

- Settings ▸ Gestures: **Hover area** and **Open after hovering for** are now stepped sliders instead of pop-up menus. Hover area runs from 33% on the left to Whole notch on the right, the delay from Instant to 1 s; the chosen value shows under each title. Stored settings and defaults are unchanged.

## [1.2.0] — 2026-12-20

### Changed

- The area of the closed notch that opens it on hover is now a setting, **Hover area** in Settings ▸ Gestures: Whole notch, 75%, 50% or 33% of the notch's width and height, centred under the top edge of the screen (default 50%). It replaces the fixed 12 pt side and 8 pt bottom margins of 1.1.0. Live activity wings still never count; clicking still opens the notch at once.
- Internal type, file and member names now follow the Widgets / Files names. The `dynamicnotch://` URL scheme, Shortcuts actions and `dnctl` are unchanged.
- Stored names follow the Widgets / Files names too, and move automatically on the first launch: the settings keys (`nookSettings` → `widgetsSettings`, `traySettings` → `filesSettings`, and the timer, Recents and Focus state), the stored section values (last opened tab, last settings pane, a turned-off Files live activity, the Capture destination), the Files folder (`Caches/<bundle id>/TrayFiles` → `Files`, with its saved file list) and the notes database (`Application Support/<bundle id>/Nook.store` → `Notes.store`). Nothing is deleted; if a move fails, that launch keeps using the old location. Going back to an older build after this migration is not supported: it would start with default settings, an empty Files tab and no notes (the data stays on disk under the new names).
- Debug builds: the DebugHooks commands `nooktab`, `nookwidget`, `nookwidgets` are now `widgetstab`, `widgetsselect`, `widgetsset`; `tray*` commands are now `files*` (`filesadd`, `filesdrag[:files|airdrop]`, …); `open:tray` is `open:files`; the settings pane ids are `widgets` and `files`. The log category `tray` is now `files`.
- Wording: settings and menus that named the sections awkwardly are reworded. Settings ▸ Files: **Keep a copy of dropped files**, **Items:**, **Remove All**; the Files live activity: **Show while there are files**; file menus and buttons: **Remove**; Downloads: **Add to Files Tab**; Capture: **Added to the Files tab**. Settings ▸ Widgets ▸ General shows **Shown** and **Manage…**; Settings ▸ Widgets ▸ Manage uses **Shown** / **Available** and **Add Widget** / **Remove Widget**.
- Fan Control: the toggle is now **Pause When Widgets Are Hidden**; its stored setting carries over.

### Fixed

- Closed notch: wide or tall media artwork is fitted inside the square artwork slot, so the notch no longer changes width with the artwork.

## [1.1.0] — 2026-12-20

### Changed

- The Nook is now called **Widgets** and the Tray is now called **Files**, in the notch's top bar, Settings, the Live Activity, the drop target, the Capture destination and help texts. New SF Symbols: `square.grid.2x2.fill` for Widgets, `folder.fill` for Files (Settings panes `square.grid.2x2` and `folder`; drop and add actions `folder.badge.plus`).
- The widget list sub-tab of Settings ▸ Widgets is now called **Manage** (Settings ▸ Widgets ▸ Manage).
- Stored settings, the `dynamicnotch://` URL scheme, Shortcuts actions and `dnctl` are unaffected: they keep their existing identifiers.
- Fan Control: under the **Automatic** profile the emergency override (all fans to maximum at the emergency temperature, 95 °C by default) no longer engages. Automatic leaves the fans to the SMC, whose own thermal management is the safety net there. There is no setting for this; every other profile keeps the override exactly as before. Switching to Automatic while the override is active releases it at once and hands the fans back to the SMC; switching from Automatic to another profile while hot engages the override at once. The high-temperature, fan-stopped and other-fan-app warnings are unchanged. The helper and its XPC protocol (version 2) are unchanged; the usual helper reinstall after an app update still applies. Bundles FanControl at commit db83d58 (untagged).
- Hovering opens the closed notch only over the middle of the camera housing: 12 pt at each side and 8 pt at the bottom edge no longer count, nor do the live activity wings and quick peeks beside the notch (clicking them still opens it). A hover during which a mouse button is held, such as moving or resizing a window, does not open the notch until the pointer leaves and comes back.
- New setting **Open after hovering for** in Settings ▸ Gestures: Instant, 100, 150, 200, 300, 500, 750 ms or 1 s (default 150 ms, was a fixed 120 ms). Clicking the closed notch still opens it at once; closing is unchanged.

### Fixed

- Closed notch: wide (e.g. 16:9) media artwork is shown whole beside the notch instead of sliding under it.

## [1.0.1] — 2026-10-21

First release with a downloadable build (`DynamicNotch-1.0.1.zip` on GitHub Releases, ad-hoc signed with Hardened Runtime, not notarized). Bundles **FanControl 1.0.1** (helper XPC protocol version 2, unchanged).

### Added

- **Install Helper… / Uninstall Helper…** in Settings ▸ Fan Control ▸ General. They run the bundled installer as root after macOS's administrator password dialog, show its output live, and check the connection again afterwards. The install button appears while the helper is not installed, is pinned to another build of the app, or is refused.
- **Bundled helper installer**: `DynamicNotch.app/Contents/Resources/manual-install/` holds FanControl's `install.sh`, `uninstall.sh` and `status.sh` (with their libraries), so no source checkout is needed: `sudo /Applications/DynamicNotch.app/Contents/Resources/manual-install/install.sh /Applications/DynamicNotch.app`.
- **CI** (GitHub Actions, `macos-26`, Xcode 26.6): the checks of `scripts/check.sh --fast` and the Xcode Debug build with the app's unit tests, on every pull request and push to `main`.
- **Release workflow**: pushing a `vX.Y.Z` tag builds the Release configuration with that version, signs it, and publishes the zip, `manual-install.tar.gz` and `SHA256SUMS.txt` with the notes from this file. `scripts/tag-release.sh` and `scripts/release-notes.sh` prepare it.

### Changed

- The version comes from the `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` build settings in `project.yml`; the build number is now `major*10000 + minor*100 + patch` (10001 for 1.0.1).
- After every update the helper has to be installed again (it pins the app's cdhash): the pane says so and offers the button.

## [1.0.0] — 2026-10-21

First release (`CFBundleShortVersionString` 1.0.0, `CFBundleVersion` 1). Built locally and ad-hoc signed; no binaries are distributed.

### Platform

- **macOS 26** or later, **Apple Silicon** MacBooks with a notch. Built with Xcode 26.6 from an XcodeGen spec (`project.yml`). English UI only.
- Bundles **FanControl 1.0.0** (helper XPC protocol version 2). The privileged helper is installed by hand with `FanControl/Support/manual-install/install.sh` (re-run after every rebuild, because the helper pins the app's cdhash).
- The only external package is `mediaremote-adapter`. Sparkle, SmoothGradient, Lottie, RichTextKit, CodeEditor/Highlightr and Defaults were replaced with first-party APIs.
- No assets from third-party apps are bundled: the app icon is generated by `Support/make-app-icon.swift`, and the only resources are the icon, `en.lproj/Localizable.strings` and the MediaRemoteAdapter bundle.

### Notch

- One notch window per screen; it opens on hover only on the screen under the pointer, waits before closing, and stays open while a menu, popover, sheet or text field is in use.
- Width and height follow the widgets that are shown; background and content share one animatable notch shape and one spring per direction.
- Closed-notch **Live Activities**: media, battery, calendar, timer (iOS Dynamic Island style, with ring countdown), downloads progress, tray, fan warnings and the volume / brightness / keyboard-backlight **HUD**.
- **Tray** with file drop into the notch and an AirDrop drop target.

### Widgets

Calendar, Media, Shortcuts, Camera (aspect-correct preview), Notes, Quick Apps, Timer (configurable presets), **Fan Control**, **Temperature**, Clipboard history, Hidden menu bar items, Reminders (EventKit), Storage, System (CPU / GPU / memory / disk), Next Up, Batteries (Mac, Magic accessories, AirPods, BLE devices), Calculator, Bluetooth, Focus (Pomodoro), Weather (Open-Meteo), Network, Audio devices (with AirPods listening-mode switch), World Clock, Keep Awake, Color Picker, Capture, Downloads, Usage (self-collected, off by default) and Displays (built-in brightness and DDC/CI for external monitors). Widgets are arranged in **pages** (two-finger swipe, ←/→, drag to reorder and move between pages).

### Fan control

- Profiles: Automatic (SMC), Quiet 3000 RPM, High 5000 RPM, Max 6800 RPM, Boost (sensor-linked to `agg:cpu`, 50 → 85 °C) and two Custom slots with a multi-point curve editor; picking a profile in the notch applies it at once.
- Power profiles (power source, lid, time of day) and app / sustained-load linked profiles, with one arbiter deciding precedence; optional Low Power Mode switching and charge limit (where the Mac supports `CHWA`).
- Sleep/wake safety, drift repair, emergency override and other-fan-app warnings come from the FanControl package.

### Automation

- `dynamicnotch://` URL scheme, App Intents / App Shortcuts and the `dnctl` command-line tool ([docs/automation.md](docs/automation.md)). Screenshots from URLs need the opt-in setting "Allow automation to take screenshots" (off by default).

### Settings

- SwiftUI `Settings` scene with fixed 760×640 panes, an About pane, and settings stored through `SettingsStore` / `@StoredSetting`.

### Known limitations

- Visual checks of several widgets are still pending on hardware; see `BUILD-LOG.md`.
- The notch window is an `NSWindow`, so clicking it can activate the app.
- `mediaremote-adapter` relies on the private `MediaRemote.framework`.

[1.0.1]: https://github.com/kinginu/DynamicNotch/releases/tag/v1.0.1
[1.0.0]: https://github.com/kinginu/DynamicNotch/releases/tag/v1.0.0
