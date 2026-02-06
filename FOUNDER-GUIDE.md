# Lock-In iOS App — Founder Guide

## What Is This

The Lock-In iOS app is a native Swift/SwiftUI application that lets users stake real money on walking and running commitments. They pay via Apple Pay, track sessions with GPS and motion sensors, and earn their stake back (plus a bonus) if they complete all sessions. If they don't, they forfeit.

The app connects to the existing Lock-In Express.js backend at `/api/v1/*`.

---

## Quick Start

### Opening the Project

1. Open **`LockIn.xcworkspace`** in Xcode (not the `.xcodeproj`)
2. Select the `LockIn` scheme in the toolbar
3. Choose an iPhone simulator or your physical device

### Running in Mock Mode

The app ships with a **mock mode** for testing the complete flow without a backend, Supabase, or Apple Pay.

**Mock mode is ON by default** via the flag in `LockInPackage/Sources/LockInFeature/Utilities/AppEnvironment.swift`:

```swift
nonisolated(unsafe) public static var _forceMockMode = true
```

In mock mode:
- Authentication is bypassed (auto-signs in as "David")
- API calls return fake in-memory data
- Apple Pay auto-succeeds after a 1-second delay
- Session tracking simulates realistic step/distance/pace data
- You can test the full flow: create commitment → start session → stop session → view profile

**To disable mock mode:** Set `_forceMockMode = false` and configure your real credentials.

You can also pass `-mock` as a launch argument in Xcode's scheme editor to enable mock mode without changing code.

### Running on a Physical Device

1. Set your Apple Developer Team in Xcode: `LockIn target → Signing & Capabilities`
2. Ensure the bundle identifier `io.lock-in.app` matches your App ID
3. Build and run on your connected iPhone

---

## App Architecture

### Tech Stack
- **Language:** Swift 6.1, SwiftUI
- **Minimum iOS:** 17.0
- **Architecture:** MVVM
- **Package Manager:** Swift Package Manager (SPM)
- **Auth:** Supabase Swift SDK + Apple Sign-In
- **Payments:** Apple Pay via PassKit
- **Tracking:** CoreLocation (GPS) + CoreMotion (pedometer + accelerometer)
- **Notifications:** Apple Push Notification service (APNs)

### Project Structure

```
LockIn/
├── LockIn.xcworkspace          ← Open this in Xcode
├── LockIn/                     ← App shell (minimal)
│   ├── LockInApp.swift            Entry point + AppDelegate for push notifications
│   └── Assets.xcassets            App icon, accent color
├── LockInPackage/              ← All feature code lives here
│   └── Sources/LockInFeature/
│       ├── Models/                Data models matching backend API
│       ├── Services/              Network, auth, location, motion, payment, notifications
│       ├── ViewModels/            Business logic connecting services to views
│       ├── Views/                 All SwiftUI screens
│       ├── Mock/                  Mock data for testing
│       └── Utilities/             Constants, extensions, environment config
└── Config/
    ├── LockIn.entitlements        App capabilities (APNs, Apple Pay, Sign in with Apple)
    └── Shared.xcconfig            Bundle ID, version, deployment target
```

### Key Files

| File | Purpose |
|------|---------|
| `AppEnvironment.swift` | Toggle mock mode on/off |
| `Constants.swift` | API URL, Supabase credentials, Apple Pay merchant ID |
| `APIService.swift` | All HTTP calls to your Express backend |
| `AuthService.swift` | Apple Sign-In + Supabase token management |
| `LocationService.swift` | GPS tracking during sessions |
| `MotionService.swift` | Step counting + motion data for fraud verification |
| `PaymentService.swift` | Apple Pay payment flow |
| `NotificationService.swift` | Push notification registration + handling |

---

## Screens

### 1. Sign-In
- "Sign in with Apple" button
- Lock-In branding with value propositions
- On success: navigates to main tab bar

### 2. Home Tab
**No active commitment:**
- Greeting with user's name
- Empty state illustration
- Past commitment stats (completed/forfeited)

**Active commitment:**
- Commitment card showing type, frequency, duration, stake, progress
- "Start Session" button
- "Cancel Commitment" link (shows refund/forfeit preview)

### 3. Active Session (Modal)
- Real-time timer, steps, distance, pace
- Pulsing "Recording" indicator
- "Stop Session" button with confirmation dialog
- In mock mode: simulates ~100 steps/min, ~3 mph walking pace

### 4. Lock In Tab (Create Commitment)
**No active commitment:**
- Step-by-step builder: type → frequency → duration → stake
- Summary card
- "Lock In" button triggers Apple Pay confirmation sheet

**Active commitment exists:**
- Shows current commitment details with progress
- Motivational message
- "What's at Stake" section showing earn-back vs forfeit scenarios

### 5. Profile Tab
- User info (name, email)
- Statistics: completed, forfeited, total staked
- Commitment history with status badges
- Notification settings (granular toggles)
- Sign out

### 6. Notification Settings
- Three toggle categories:
  - **Session Reminders** — "You have a session due today!"
  - **Progress Updates** — "3 of 6 sessions completed!"
  - **Urgency Alerts** — "Last chance! Complete by midnight or forfeit $20"
- Shows warning if system notifications are disabled with link to Settings
- Info card about why notifications matter

---

## API Integration

The app calls your Express backend at the base URL configured in `Constants.swift`.

### Endpoints Used

| Method | Endpoint | Purpose |
|--------|----------|---------|
| `GET` | `/api/v1/users/` | Fetch current user profile |
| `GET` | `/api/v1/commitments/` | List all commitments (history) |
| `GET` | `/api/v1/commitments/active` | Get the user's active commitment |
| `POST` | `/api/v1/commitments/` | Create a new commitment |
| `GET` | `/api/v1/commitments/:id/cancel` | Preview cancellation (refund vs forfeit) |
| `POST` | `/api/v1/commitments/:id/cancel` | Execute cancellation |

### Auth Flow
1. User taps "Sign in with Apple"
2. iOS returns an Apple ID credential with an identity token
3. App sends the token to Supabase: `signInWithIdToken(provider: .apple)`
4. Supabase returns a JWT session
5. All subsequent API calls include `Authorization: Bearer {jwt}`

### Response Format
The app expects your standard envelope:
```json
{ "success": true, "data": { ... } }
```
Errors:
```json
{ "success": false, "statusCode": 400, "name": "BadRequest", "message": "..." }
```

---

## Before Going to Production

### 1. Supabase Credentials
In `Constants.swift`, replace:
```swift
static let supabaseURL = "https://your-project.supabase.co"
static let supabaseAnonKey = "your-anon-key"
```

### 2. API Base URL
```swift
static let apiBaseURL = "https://api.lock-in.io"
```

### 3. Apple Pay
1. Create a Merchant ID in [Apple Developer → Certificates](https://developer.apple.com/account/resources/identifiers/list/merchant)
2. Use identifier: `merchant.io.lock-in`
3. Create a payment processing certificate
4. Update `Constants.swift` if using a different merchant ID

### 4. Apple Push Notifications (APNs)
1. Enable Push Notifications in your App ID on Apple Developer portal
2. Create an APNs Key (or certificate) in [Keys](https://developer.apple.com/account/resources/authkeys/list)
3. Configure your backend to send push notifications using the APNs key
4. The app registers the device token in `NotificationService.didRegisterForRemoteNotifications`
5. **TODO:** Add a backend endpoint to receive and store device tokens

### 5. Sign in with Apple
1. Enable "Sign in with Apple" capability in your App ID
2. This is already configured in the entitlements file

### 6. Disable Mock Mode
In `AppEnvironment.swift`:
```swift
nonisolated(unsafe) public static var _forceMockMode = false
```

### 7. Backend Endpoints Needed
The following endpoints are referenced by the app but may not be fully implemented yet:
- **Session endpoints** — Start/stop session, submit GPS/motion samples
- **Device token endpoint** — Store APNs device tokens for push notifications
- **User profile** — The `/users/` endpoint needs to return the full user model

---

## Commitment Types

Currently the app supports two commitment types:

| Type | Goal Metric | Tracking |
|------|-------------|----------|
| **Walking** | Steps | CMPedometer (steps) + GPS (route) |
| **Running** | Miles | CMPedometer (distance) + GPS (route) |

The backend schema supports `sleep` and `screentime` as well, but these are not yet implemented in the iOS app.

---

## Session Verification

During an active session, the app collects:

1. **GPS Samples** — Latitude, longitude, speed, heading, accuracy every ~5 meters of movement
2. **Motion Samples** — Accelerometer + gyroscope data at 10 Hz for fraud detection
3. **Pedometer Data** — Real-time step count and distance from the phone's motion coprocessor

This data is designed to be sent to the backend for server-side verification to prevent users from faking sessions (e.g., shaking the phone or driving in a car).

---

## Design Language

- **Background:** White / system background
- **Primary color:** Green `#3EAD5A` — matches lock-in.io
- **Cards:** Rounded corners (16pt), soft shadow
- **Typography:** SF Pro (system), with rounded design for numbers
- **Status badges:** Colored capsules (green=active, green=completed, red=forfeited, gray=cancelled)
- **Toasts:** Slide in from top, auto-dismiss after 3 seconds
- **Buttons:** Full-width, 14pt corner radius, green primary / black for Apple Pay

---

## Dependencies

| Package | Purpose | License |
|---------|---------|---------|
| [supabase-swift](https://github.com/supabase/supabase-swift) | Authentication + token management | MIT |

Everything else uses native Apple frameworks — no third-party UI libraries, analytics SDKs, or crash reporters are included. Add them as needed.

---

## Common Tasks

### Adding a new commitment type
1. Add the case to `CommitmentType` enum in `Models/Commitment.swift`
2. Add `displayName`, `icon`, and `defaultGoal` properties
3. The create commitment form automatically picks up new cases from `CaseIterable`

### Changing the stake presets
Edit `CommitmentViewModel.swift`:
```swift
public var stakePresetOptions: [Int] {
    [500, 1000, 2000, 5000] // cents
}
```

### Adding a new notification type
1. Add handling in `NotificationService.handleNotificationTap(type:)`
2. Add a toggle in `NotificationSettingsView`
3. Configure the backend to send the new notification type

### Changing the green accent color
Edit `Constants.swift`:
```swift
public static let primary = Color(red: 0.24, green: 0.68, blue: 0.35)
```
