# CLAUDE.md — Ryduu Driver App

Driver app source. Shared build constraints and MVVM rules are in the root `../CLAUDE.md`.

## Build

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
  /Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild \
  -scheme "Ryduu-Driver" \
  -project "../Ryduu.xcodeproj" \
  -destination "generic/platform=iOS Simulator" \
  build 2>&1 | grep -E "error:|Build succeeded|BUILD FAILED"
```

> Note: The `Ryduu-Driver` Xcode target does not exist yet. Add it in Xcode (File → New → Target → App) with source folder set to `Driver/` before running this build command.

## Folder Layout (planned)

```
Driver/
  Models/           — Driver-specific value types
  Services/         — API, auth, location (separate from Rider; may share patterns)
  ViewModels/       — @MainActor ObservableObject classes
  *.swift           — SwiftUI View structs
  Theme.swift       — Design tokens (may share Color.Ryduu.* palette)
  Extensions.swift  — Shared utilities
  AppRouter.swift   — Driver navigation state machine (separate from Rider's)
  ContentView.swift — Root view
  RyduuDriverApp.swift — @main entry point
  Assets.xcassets
```

## Architecture Notes

- Driver app has its **own** `AppRouter` and `AppScreen` enum — separate from Rider's navigation graph.
- Driver app has its **own** tab bar with driver-specific tabs (e.g. Go Online, Earnings, Profile).
- Shared patterns (MVVM, design tokens, `Extensions.swift` components) mirror the Rider app — see `../CLAUDE.md`.
- Location tracking for the driver uses continuous high-accuracy updates; use `CLActivityType.automotiveNavigation`.

## Screen Flow (planned)

```
Splash → Login → OTPView → HomeView (driver map, go-online toggle)
  → RideRequestView → RideAcceptedView → PickupView → TripActiveView
  → TripCompletedView → EarningsView
```
