# calc_test

A small Flutter app with three tabs (Arabic UI):

- **الحاسبة / Calculator**: `+ − × ÷`, decimals, `±`, `%`, chained operations; swipe the display to delete a digit.
- **الساعة / Clock**: analog and digital clock with the date.
- **المنبه / Alarm**: add alarms (tap to change the time, long-press to name one, tap "مرة واحدة/يومياً" to toggle repeat, swipe to delete). Alarms are saved on the device; a ringing alarm plays a sound and vibrates, with **إيقاف** (stop) and **غفوة ٥ دقائق** (snooze).

> Alarms ring only while the app is open or recently backgrounded; they do not wake a closed app.

## Run

The repo contains the Dart sources only. Generate the platform folders once, then run:

```bash
flutter create .
flutter pub get
flutter run
```

## Test

```bash
flutter test
```

## APK

Every push to any branch builds a release APK in GitHub Actions (`.github/workflows/build-apk.yml`); download it from the run's **Artifacts**.

## Firebase App Distribution

Each push to any branch also uploads the APK to Firebase App Distribution. Setup:

- Secret `FIREBASE_SERVICE_ACCOUNT` in the `main` environment: the service account JSON key (role *Firebase App Distribution Admin*).
- An Android app registered in that Firebase project with package `com.example.calc_test`.
- Optional repo variables: `FIREBASE_APP_ID` (skips the lookup by package name),
  `FIREBASE_TESTER_GROUPS` (e.g. `testers`) and `FIREBASE_TESTERS` (comma-separated emails).
