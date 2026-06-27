# CLAUDE.md — Ryduu Monorepo

Guidance for Claude Code when working in this repository.
App-specific details live in `Rider/CLAUDE.md` and `Driver/CLAUDE.md`.

## Project Layout

```
ryduu-ios/
  Ryduu.xcodeproj      — single project; one target per app
  Ryduu.xcworkspace    — open this in Xcode; choose scheme from toolbar
  Rider/               — Rider app source (PBXFileSystemSynchronizedRootGroup → Ryduu-Rider target)
  Driver/              — Driver app source (PBXFileSystemSynchronizedRootGroup → Ryduu-Driver target, future)
```

`PBXFileSystemSynchronizedRootGroup` is used for each app folder — any `.swift` file added to or deleted from `Rider/` (or `Driver/`) and their subdirectories is automatically included/excluded from the corresponding build target. No `project.pbxproj` edits needed for source files.

## Key Build Constraints

- **Deployment target**: iOS 16.0 — do not use APIs newer than iOS 16.
- **Swift version**: 5.0 language mode (`SWIFT_VERSION = 5.0` in pbxproj).
- **`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`** — all types implicitly run on MainActor. Explicit `@MainActor` on classes is still preferred for clarity.
- `onChange(of:)` must use the **single-parameter closure** form (`{ newVal in }`) — the two-parameter form requires iOS 17.
- Implicit switch-case returns (e.g. `case .foo: "bar"` without `return`) require Swift 5.9+. Always write `return` explicitly.
- Use `foregroundColor` (not `foregroundStyle`) when tinting `Text` runs joined with `+`.
- Do not use `UIScreen.main.bounds` (deprecated iOS 16); use `GeometryReader` instead.

No test targets exist yet.

## MVVM Architecture (both apps)

**Layers:**
- `Models/` — Pure value types (`struct`/`enum`). No SwiftUI imports.
- `ViewModels/` — `@MainActor` `ObservableObject` classes with `@Published` state.
- `*.swift` (root of app folder) — SwiftUI `View` structs.

**ViewModel pattern:** Views own their VM via `@StateObject private var viewModel = FooViewModel()`. Navigation is passed as a parameter — VMs never hold a reference to `AppRouter`:
```swift
func confirm(router: AppRouter) {
    router.navigate(to: .nextScreen)
}
```

**View conventions:**
- Each screen is a single `struct` conforming to `View`, broken into `private var` computed sub-views.
- Private child components in the same file are `private struct`, not separate files.
- Models used as `ForEach` identifiers must have **stable IDs** — explicit `String` IDs on structs. Never use `UUID()` inside a struct property.
- Map/background layers use `GeometryReader` + `ignoresSafeArea()` in a `ZStack` behind content.

## Design Tokens

All shared colors and fonts live in each app's `Theme.swift`:

- `Color.Ryduu.*` — `orange`, `green`, `yellow`, `darkGreen`, `cream`, `mapGreen`, `inputBackground`, `gray1`, `gray2`
- `Font.Ryduu.heading(_:)` / `.subheading(_:)` / `.body(_:)` / `.caption(_:)` — system fonts at fixed weights

Never use raw color literals or `.system(size:weight:)` directly in view files.

## Shared Components (`Extensions.swift` in each app)

- `Color(hex:)` — 3-char and 6-char hex initializer
- `Text.ryduuLogo` — two-toned "Ryd**uu**" logo text
- `RyduuPrimaryButtonStyle` — full-width 56 pt pill button; accepts optional `background:` and `foreground:` overrides
- `BackButton` — circular white shadow button with chevron; takes an `action` closure
