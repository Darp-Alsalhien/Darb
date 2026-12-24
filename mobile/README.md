# Darb mobile (Flutter)

Android + iOS client for the Darb Spring Boot API.

## Toolchain

- **Flutter:** 3.50.3 (Dart 3.14.3), pinned via `.fvmrc`
- SDK path (this environment): `/root/fvm/versions/3.50.3`
- With [FVM](https://fvm.app): `fvm use 3.50.3` then `fvm flutter …`

```bash
export PATH="/root/fvm/versions/3.50.3/bin:$PATH"
# git safe.directory may be needed once for the SDK checkout
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=safe.directory GIT_CONFIG_VALUE_0='*'
# Android builds (this host)
export ANDROID_HOME=/usr/lib/android-sdk
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
```

## Run

```bash
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8089
# or web smoke: flutter run -d web-server --web-port=7357 --dart-define=API_BASE_URL=http://127.0.0.1:8089
# or Android APK: flutter build apk --debug --dart-define=API_BASE_URL=http://10.0.2.2:8089
```

AVD on this host: `darb_api35` (API 35 google_apis x86_64).

| Host | `API_BASE_URL` |
| --- | --- |
| Android emulator | `http://10.0.2.2:8089` (default) |
| iOS simulator | `http://127.0.0.1:8089` |
| Physical device | Your machine LAN IP + `:8089` |

Backend must be up (`just backend-run` from repo root).

### Platforms

| Platform | Status on this Linux agent host |
| --- | --- |
| Android emulator | Supported (`darb_api35`). Prefer **release** APK on low-RAM hosts. |
| iOS simulator | **Blocked** — needs macOS + Xcode (no remote Mac environment linked). |

Headless AVDs here use software Vulkan (`lavapipe`). Flutter Impeller is disabled in
`android/app/src/main/AndroidManifest.xml` so the emulator does not crash on launch.
`INTERNET` + cleartext are enabled in the main manifest for local HTTP APIs.

```bash
# Release APK (smaller; safer on 8GB hosts)
flutter build apk --release --dart-define=API_BASE_URL=http://10.0.2.2:8089
# Cap Gradle heap if the host is memory-constrained (already set in android/gradle.properties)
```

## Architecture

Feature-first Clean Architecture (`presentation` → `domain` ← `data`), DIP via `get_it`.

```
lib/
  app/           # composition root, router, theme registry
  core/          # Failure, ApiClient, TokenStore
  features/<x>/  # vertical slices
  l10n/          # en / ar / de
```

### Swapping UX / UI

The app follows the system appearance (`ThemeMode.system`). Light is **Sanctuary Day**
(`kLightTheme`) and dark is **Sanctuary Night** (`kDarkTheme`) in `lib/app/di.dart`.

1. Change `kLightTheme` / `kDarkTheme` to another `AppThemeId` (`lanternNight`,
   `pulseGrove`, `livingZellij`, `sanctuaryDay`, `sanctuaryNight`), **or**
2. Add a new token file under `lib/app/theme/themes/` and map it in `AppTheme.tokensFor`.

`AppTheme.build(id)` still accepts a single positional argument. Pass the optional
named `locale` so Arabic uses Noto Naskh Arabic for display type.

Screens read `AppThemeTokens.of(context)` — they do not hard-code brand colors.

## Tests

```bash
flutter test
flutter analyze
```

## Auth API

- `POST /api/v1/auth/login`
- `POST /api/v1/auth/refresh`
