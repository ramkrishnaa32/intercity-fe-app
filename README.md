# InterCity Mobile (Flutter)

Cross-platform Flutter client for the InterCity shared-travel platform.

This commit ships the **auth vertical slice**:
splash → phone login → OTP verify → home (profile read + edit) → sign out,
wired to the FastAPI backend in `../intercity-be-app`.

## Stack

- Flutter 3.44 / Dart 3.12
- Routing: `go_router`
- State: `flutter_riverpod` (Notifier-based `AuthController`)
- HTTP: `dio` with a single bearer-token interceptor
- Token store: `flutter_secure_storage`
- Targets currently wired: **web + macOS**. Add Android once Android Studio +
  SDK are installed; add iOS once Xcode is fully provisioned.

## Layout

```
lib/
  config/      api_config.dart        Base URL (dart-define overridable)
  models/      user.dart, auth.dart   Plain Dart DTOs
  services/    api_client.dart        Dio + auth interceptor
               auth_service.dart      login / verify / me / updateMe
               token_storage.dart     Secure-storage wrapper
  providers/   api_providers.dart     Dio + AuthService providers
               auth_provider.dart     AuthController (Loading/SignedOut/SignedIn)
  routes/      app_router.dart        go_router with redirect on auth state
  screens/     splash, login, otp, home
  utils/       api_errors.dart        Dio -> ApiException normaliser
main.dart                              ProviderScope + MaterialApp.router
test/
  widget_test.dart                       smoke
  auth_service_integration_test.dart     live BE round-trip
```

## Run locally

```bash
# 1. Make sure the backend is running on http://127.0.0.1:8000
#    (see ../intercity-be-app/README.md)

# 2. Get deps
flutter pub get

# 3. Pick a target and run

# Web (any browser):
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000

# Or a headless web-server (Cursor / curl friendly):
flutter run -d web-server --web-port 5050 \
    --dart-define=API_BASE_URL=http://127.0.0.1:8000

# macOS desktop:
flutter run -d macos --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

### Base URL by platform

| Target | `API_BASE_URL` |
|---|---|
| Web / macOS desktop | `http://127.0.0.1:8000` (default) |
| Android emulator (later) | `http://10.0.2.2:8000` |
| Physical phone | `http://<dev-machine-LAN-IP>:8000` |

## Test

```bash
# Unit + widget tests (no backend required)
flutter test test/widget_test.dart

# Integration test against a live backend (skipped if BE not reachable)
flutter test test/auth_service_integration_test.dart

# Everything
flutter test
```

## Auth flow at a glance

1. Splash mounts → `AuthController._restore()` reads the token from secure
   storage. No token → state `AuthSignedOut`; valid token → `/users/me` →
   `AuthSignedIn`. Router redirects accordingly.
2. Login screen calls `POST /auth/login`. In dev the backend returns the OTP
   (`123456`) in the response so the OTP screen prefills it.
3. OTP screen calls `POST /auth/verify`. The token is persisted via
   `flutter_secure_storage` and the user is fetched into `AuthSignedIn`,
   which triggers a router redirect to `/home`.
4. Home screen reads the user from state and offers profile edit (PUT
   `/users/me`) and sign-out (clears the token).

## Conventions

- Service layer (`services/`) never throws raw `DioException` — always
  `ApiException` via `utils/api_errors.dart`.
- All HTTP calls go through the single Dio instance from `dioProvider`. The
  bearer interceptor is the only place tokens touch the wire.
- Screens are `ConsumerWidget` / `ConsumerStatefulWidget`. State lives in
  Riverpod, not in screen state, beyond local UI concerns (loading flags,
  text controllers).

## Roadmap

- Trips: search (PostGIS), detail, create.
- Bookings: book seat, my bookings.
- Maps: Google Places autocomplete on source/destination.
- Push: FCM on booking events.
- Add Android target once Android Studio + SDK are installed.
