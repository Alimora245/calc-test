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

Every push to `main` builds a release APK in GitHub Actions (`.github/workflows/build-apk.yml`); download it from the run's **Artifacts**.
