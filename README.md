# KrishiMitra – Smart Farmers Super App

**Part 1:** project scaffold, theme system, splash → welcome flow.
**Part 2 (new):** full authentication — Login, Signup, Forgot Password,
Email Verification, Auto-Login, Logout, and the Firestore user profile.

## What's included so far

```
krishimitra/
├── pubspec.yaml
├── analysis_options.yaml
├── firestore.rules                    (users collection rules)
├── assets/
│   ├── images/  icons/  lottie/  translations/   (empty, ready for content)
└── lib/
    ├── main.dart                       (AuthGate: routes by auth status)
    ├── firebase_options.dart           (template — see setup below)
    ├── core/
    │   ├── constants/app_constants.dart
    │   ├── theme/
    │   │   ├── app_colors.dart
    │   │   └── app_theme.dart
    │   ├── services/
    │   │   ├── auth_service.dart       (FirebaseAuth wrapper)
    │   │   └── user_service.dart       (Firestore user CRUD)
    │   └── utils/
    │       ├── validators.dart
    │       └── auth_error_mapper.dart
    ├── models/
    │   └── user_model.dart
    ├── providers/
    │   ├── theme_provider.dart
    │   ├── locale_provider.dart
    │   └── auth_provider.dart          (AuthStatus state machine)
    ├── widgets/
    │   ├── app_text_field.dart
    │   └── primary_button.dart
    └── screens/
        ├── auth/
        │   ├── splash_screen.dart
        │   ├── welcome_screen.dart
        │   ├── login_screen.dart
        │   ├── signup_screen.dart
        │   ├── forgot_password_screen.dart
        │   └── email_verification_screen.dart
        └── home/
            └── home_screen.dart         (temporary — full dashboard later)
```

Folders `core/services` (product/notification services), `models`
(product/weather/notification models), `screens/{weather,marketplace,
crop_detection,profile,admin}` are still empty — filled in as each
module is built in upcoming parts.

## What Part 2 added

- **Firebase Auth wiring** (`auth_service.dart`) — signup, login,
  password reset, email verification, sign out.
- **Firestore user profiles** (`user_service.dart`, `user_model.dart`)
  — written on signup with `uid, name, email, phone, location, role,
  createdAt`, matching the spec exactly.
- **`AuthProvider`** — a single `AuthStatus` state machine
  (`unknown → unauthenticated / emailNotVerified / authenticated`)
  that drives the whole app. Also handles:
  - **Auto-login**: listens to `authStateChanges()`, so a returning
    signed-in + verified user skips straight to Home.
  - **Offline profile caching**: profile is cached to
    SharedPreferences on every successful fetch; if Firestore can't be
    reached (offline), the cached copy is used and a small "offline"
    banner shows on Home.
- **Screens**: Login, Signup (with Farmer/Admin role picker), Forgot
  Password (with a success state), Email Verification (auto-polls
  every 5s and moves on by itself once verified, plus a manual
  "I've Verified" button and resend-with-cooldown).
- **`firestore.rules`** — owner/admin-scoped rules for the `users`
  collection; everything else denied by default until those
  collections exist.
- Friendly error messages for every common Firebase Auth error code
  (`core/utils/auth_error_mapper.dart`) instead of raw error codes.

## Setup steps

1. **Get Flutter**: make sure you're on the latest stable channel
   (`flutter --version`, then `flutter upgrade` if needed).

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure Firebase** (required before running — the app will
   still launch without this, but any Firebase-backed screen added in
   later parts will fail until it's done):
   ```bash
   dart pub global activate flutterfire_cli
   npm install -g firebase-tools
   firebase login
   flutterfire configure
   ```
   This creates a real `lib/firebase_options.dart` for your own Firebase
   project, replacing the placeholder values in the current file, and
   registers the Android/iOS apps automatically.

   In the Firebase console, enable:
   - **Authentication** → Email/Password sign-in method
   - **Cloud Firestore** → create database (start in test mode for dev)
   - **Storage** → default bucket
   - **Cloud Messaging** → no extra setup needed to enable

4. **Weather API key**: this app uses OpenWeatherMap (added in the
   Weather module). Get a free key at https://openweathermap.org/api
   and put it in `lib/core/constants/app_constants.dart`
   (`openWeatherApiKey`).

5. **Run it**:
   ```bash
   flutter run
   ```

## What you'll see right now

Splash screen (2s) → **Welcome** screen → **Login** or **Signup**.
After signup you land on **Email Verification** (auto-checks every
5 seconds); once verified, you land on a simple **Home** screen
showing your live Firestore profile and a working Logout button.
Close and reopen the app while signed in and verified — you'll skip
straight to Home, no re-login needed (auto-login).

This all requires a configured Firebase project (see setup steps
above) — without it, Auth/Firestore calls will fail with a friendly
error message rather than crashing.

## Design tokens in use

| Token | Value |
|---|---|
| Primary Green | `#2E7D32` |
| Secondary Green | `#66BB6A` |
| Accent Yellow | `#F9A825` |

Material 3, Poppins (via `google_fonts`), light + dark theme both fully
defined in `core/theme/app_theme.dart`.

---
**Next up — Part 3**: the real Home Dashboard (greeting, profile photo,
search bar, weather card, feature grid, bottom navigation) once you
confirm this part looks good.
