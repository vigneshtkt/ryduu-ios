# CLAUDE.md — Ryduu Rider App

Rider (passenger) app source. Shared build constraints and MVVM rules are in the root `../CLAUDE.md`.

## Build

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
  /Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild \
  -scheme "Ryduu-Rider" \
  -project "../Ryduu.xcodeproj" \
  -destination "generic/platform=iOS Simulator" \
  build 2>&1 | grep -E "error:|Build succeeded|BUILD FAILED"
```

## Folder Layout

```
Rider/
  Models/          — Pure value types (struct/enum). No SwiftUI imports.
  Services/        — API, auth, keychain, location
  ViewModels/      — @MainActor ObservableObject classes
  *.swift          — SwiftUI View structs (flat in root)
  Theme.swift      — Design tokens (colors + fonts)
  Extensions.swift — Shared utilities and components
  RyduuTabBar.swift — Bottom navigation bar
  AppRouter.swift  — Navigation state machine
  ContentView.swift — Root view, owns AppRouter
  RyduuRiderApp.swift — @main entry point
  Assets.xcassets
  Coimbatore.gpx   — Simulator location (Coimbatore city center 11.0168, 76.9558)
```

## Navigation

`AppRouter` owns a single `@Published var screen: AppScreen`. `ContentView` switches on it for full-screen swaps (`.easeInOut(duration: 0.35)`). No `NavigationStack` or sheet state anywhere.

`AppRouter` is injected once via `.environmentObject(router)` in `ContentView`; accessed in children via `@EnvironmentObject var router: AppRouter`.

**Screen flow (linear):**
```
Splash (2.5 s auto-advance)
  → Login → OTPView → (inline success popup) → LocationSearchView
  → DriverFoundView → RideInProgressView
  → VehicleSelectionView → TripCompletedView → RateDriverView → WalletView
```

`AppRouter` extras:
- `var pendingPhone: String` — raw 10-digit phone stored after send-OTP
- `var pendingOTP: String` — OTP returned by API, auto-filled in OTPView

## Tab Bar

`RyduuTabBar` is embedded as the last item in a `VStack(spacing: 0)` on every post-login screen.
Three tabs:
- **Home** (`house.fill`) → `.locationSearch` — active for all ride-flow screens (`.locationSearch`, `.vehicleSelection`, `.driverFound`, `.rideInProgress`, `.tripCompleted`, `.rateDriver`)
- **Ride** (`clock.arrow.circlepath`) → `.rideHistory` — active when `router.screen == .rideHistory`
- **Profile** (`person.fill`) → `.profile` — active when `router.screen == .profile`

Wallet is not a tab bar item; it is reachable from Profile → "Wallet & Payments" menu row.

## Services

| File | Responsibility |
|---|---|
| `Services/APIConstants.swift` | Base URL + all endpoint paths (`API.Auth.*`, `API.Rider.*`, `API.Users.*`) |
| `Services/AuthService.swift` | `sendOTP`, `verifyOTP`, `refreshToken`, `getProfile`, `getUser(userId:)` |
| `Services/KeychainService.swift` | Token persistence (`.accessToken`, `.refreshToken`, `.userId`) |
| `Services/LocationManager.swift` | `CLLocationManager` wrapper; `@Published location`, `authorizationStatus` |

## ViewModels

| File | Owns |
|---|---|
| `ViewModels/LoginViewModel.swift` | Phone validation, send-OTP, stores result in `AppRouter.pendingOTP` |
| `ViewModels/AuthViewModel.swift` | OTP digit state, verify, `isVerified` flag, resend with auto-fill |
| `ViewModels/UserSession.swift` | App-wide user state (`@EnvironmentObject`), token refresh on 401, logout |
| `ViewModels/HomeMapViewModel.swift` | `isFollowingUser`, wraps `LocationManager`, `recenter()` |
| Others | `DriverFoundViewModel`, `RideInProgressViewModel`, `VehicleSelectionViewModel`, `TripCompletedViewModel`, `RateDriverViewModel`, `WalletViewModel`, `LocationSearchViewModel` |

**UserSession** is owned at app root as `@StateObject` in `RyduuRiderApp`, injected via `.environmentObject(session)`. Call `session.load()` on screens that need live user data. `session.logout()` clears Keychain + `currentUser`.

## Map Screen (LocationSearchView)

Full-screen `MKMapView` via `HomeMapView` (`UIViewRepresentable`).
- `userTrackingMode = .follow` by default; Coordinator sets `isFollowingUser = false` on manual pan.
- Custom user dot: green circle + white border + semi-transparent pulse ring via `MKAnnotationView`.
- Floating search bar (material blur) at top with safe-area padding from `GeometryReader`.
- Recenter button appears (animated) when `!mapViewModel.isFollowingUser`.
- `RyduuTabBar()` pinned at bottom.

## Models Reference

| Model | Key Fields |
|---|---|
| `Driver` | `name`, `rating`, `vehiclePlate`, `etaMinutes` + computed display strings |
| `RideBooking` | fare breakdown fields + `totalFare`, `formattedTotal` |
| `VehicleOption` | `name`, `icon`, `etaMinutes`, `priceRupees?` — `VehicleOption.all` is the default list |
| `PaymentMethod` | `id: String`, `name`, `icon`, `subtitle` — `PaymentMethod.all` is the default list |
| `Transaction` | `type: TransactionType` (`.debit`/`.credit`), `formattedAmount` |
