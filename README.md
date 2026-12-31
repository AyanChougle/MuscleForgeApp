# MuscleForge

Home workouts, food logging and progress tracking for building muscle. Flutter, offline first, no account.

## Features

- **Home:** calories left, macros, next workout and today's meals
- **Food logging:** search, voice, custom foods and recipes, with portions in grams or your own units
- **Diary:** day, week and month views; edit, move, copy, delete and undo
- **Progress:** nutrition averages, weight history and the 12-week programme
- **Training:** guided sessions with set tracking and rest timer
- **Reminders:** meals and protein, with quiet hours
- **Backup:** one JSON file, plus CSV export of the diary and weights

Photo recognition is off until you connect a server. See below.

## Run it

Flutter 3.44 or later.

```bash
flutter pub get
flutter run
flutter test
```

CI is pinned to Flutter 3.44.0. Newer Flutter releases may ask for a newer Gradle version in
`android/gradle/wrapper/gradle-wrapper.properties`. `flutter_local_notifications` stays on 19.x until the
Android build moves to Android Gradle plugin 9.

## Release build

1. Create a keystore and keep it safe:
   `keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Copy `android/key.properties.example` to `android/key.properties` and fill it in. Git ignores both files.
3. Run `flutter build appbundle --release`

GitHub Actions can sign too. Add these repository secrets, and each push builds a signed Play Store bundle:
`ANDROID_KEYSTORE_BASE64` (the keystore file as base64), `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD` and
`ANDROID_KEY_ALIAS`.

Without `key.properties`, release builds use debug keys, which the Play Store rejects. The application ID is
`com.vertexzentara.muscleforge` and cannot change after the first release.

## Structure

```
lib/
  core/          dates, formatting, IDs
  data/          database, repositories, starter foods, workouts, sample meals
  models/        plain data classes and AppState
  services/      nutrition maths, analytics, voice parser, reminders, backup, photo client
  screens/       one folder per area
  widgets/       shared components, charts, DataView
```

- SQLite is the only source of truth. Repositories write to it, then `Repos` notifies the screens.
- `DataView` handles loading, error and content states and reloads after each save.
- Food entries store a copy of their nutrients, so editing a food never changes history.
- Averages use only days the user has finished. An unlogged day is never counted as zero.
- To change the database, raise `AppDatabase.version` and add a new numbered step. Never edit a released one.

## Food data

The 201 starter foods in `lib/data/seed/food_seed.dart` focus on Indian dishes, with other spellings, typical
portions and an oil setting. Values are rounded approximations, labelled "Typical value" in the app. They do not
come from a licensed database. Have them checked before a public release.

Every entry stores a likely calorie range from two errors: how much the recipe varies (`spread`) and how the
portion was measured. After 14 finished days and 4 weigh-ins, the calorie check compares the log with the weight
trend and can suggest a new target.

## Photo recognition

The camera buttons stay hidden until you build with your server address:

```bash
flutter build apk --dart-define=FOOD_API_URL=https://api.example.com
```

The app sends `POST /v1/food-recognition` (multipart: `image`, `locale`; header `Idempotency-Key`) and expects:

```json
{"items": [{"label": "Rajma", "candidates": ["Chole"], "grams": 180, "grams_low": 140, "grams_high": 230, "confidence": 0.62}]}
```

Keep the AI provider key on the server. Add rate limits and access control there before release. The app
calculates nutrition itself, and nothing counts until the user confirms it.
