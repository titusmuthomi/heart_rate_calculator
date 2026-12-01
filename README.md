# heart_rate_calculator

Flutter Training Resource

Estimates maximum heart rate and training zones. Estimates only, not medical advice.

## Features

- Age input (10-100) and optional resting heart rate (30-120, must be below max HR), with inline validation.
- Choice of max HR formula: Classic (220 - age), Tanaka (208 - 0.7 x age), Gulati (206 - 0.88 x age, women).
- Five zones (50-60, 60-70, 70-80, 80-90, 90-100 percent) shown as a colour strip and a list with bpm ranges. With a resting HR the zones use the Karvonen method, (max - resting) x intensity + resting; otherwise percent of max.
- Pulse check: enter a pulse to see which zone it is in.
- Save calculations to a persisted History tab (max 50); tap one to reopen it, delete single entries or clear all.
- Light, dark or system theme, persisted.

## Structure

- `lib/main.dart` app root and theme state
- `lib/home_page.dart` tab shell and history handling
- `lib/calculator_page.dart` inputs, results, zone strip
- `lib/history_page.dart`, `lib/history.dart` saved calculations
- `lib/zones.dart` formulas, zone maths, validators
- `lib/store.dart`, `lib/theme.dart` persistence and theming

Dependency: `shared_preferences`.

## Setup and run

This repo contains only Dart sources (`lib/`, `test/`, `pubspec.yaml`, `analysis_options.yaml`). Platform folders (`android/`, `ios/`, `web/`, ...) are not included and are git-ignored. Generate them once, in the repo root:

```
flutter create .
flutter pub get
flutter run
```

Requires Flutter with Dart >= 3.3. Light and dark themes follow the system setting; the app bar button cycles system, light, dark and remembers the choice.

## Tests and analysis

```
flutter test
flutter analyze
```

Tests (`test/`): formulas, percent and Karvonen zones, zone lookup, validators, persistence, and widget tests for zones, validation, formula switching, pulse check, history and theme.
