<div dir="rtl">

# دَوَّام

**متتبع عاداتك اليومية في رمضان وطول السنة.** الصلوات والسنن، والأذكار، وورد القرآن، وقيام الليل، ومحاسبة النفس، في تطبيق بسيط بالعربي ومن اليمين للشمال.

</div>

**Dawam** is an Arabic, right-to-left habit tracker for daily worship, built with Flutter for iOS and Android. It works all year and switches to a Ramadan mode (iftar countdown, taraweeh) automatically.

## Screenshots

| Today | Prayers | Quran |
|:---:|:---:|:---:|
| <img src="docs/screenshots/01-today.png" width="230"> | <img src="docs/screenshots/02-prayers.png" width="230"> | <img src="docs/screenshots/03-quran.png" width="230"> |

| Adhkar counter | Monthly progress | Settings | Self-review |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/04-adhkar.png" width="200"> | <img src="docs/screenshots/05-progress.png" width="200"> | <img src="docs/screenshots/06-settings.png" width="200"> | <img src="docs/screenshots/07-muhasaba.png" width="200"> |

## Features

- **Today screen with tabs**: prayer, adhkar, Quran, night.
  - Five prayers, each with its sunan rawatib, repeating the adhan, the dua after the adhan and after-prayer adhkar.
  - Private prayer review: khushoo, on time or late, and a note to yourself.
  - Points for every habit and a daily percentage ring.
- **Prayer times** calculated on the phone (no server), using the Kuwait method by default.
  - Also Egypt, Umm al-Qura and Muslim World League.
  - Countdown to the next prayer, using the phone's location.
- **Ramadan mode**: automatic, always on, or off.
  - Shows the iftar countdown and taraweeh.
  - Outside Ramadan it shows voluntary fasting instead.
- **Excused days**: pauses prayer points only. The percentage is based on what was possible that day.
- **Quran plan**: number of khatmas × duration gives the daily pages, with a 30-juz grid.
- **Adhkar counter**: morning, evening, sleep, after prayer, plus 100× tahlil and tasbeeh, with haptic feedback.
- **Hadith**: hadith of the day, browsing and search.
  - Four books: Bukhari, Muslim, an-Nawawi's 40 and 40 Hadith Qudsi.
  - Loaded from an open-source API and cached on the phone.
- **Monthly progress**: a Hijri calendar heatmap.
  - Marks the odd nights of the last ten in Ramadan, and the white days in other months.
  - Shows points per habit.
- **Self-review (محاسبة النفس)**: kindness to parents, a categorized dua journal, charity ideas and repentance streak counters. Private, with no points.
- **Personal look**: four light colour themes and four animated companions (duck, cat, bunny, lantern).

Everything is stored on the phone. No account and no server.

## Tech

| Need | Package |
|---|---|
| Prayer times | [`adhan`](https://pub.dev/packages/adhan) |
| Location / city | `geolocator`, `geocoding` |
| Hijri date | `hijri` (with a ±2 day adjustment in settings) |
| Storage | `shared_preferences` |
| Hadith API | `http` + [fawazahmed0/hadith-api](https://github.com/fawazahmed0/hadith-api) (public domain, served by jsDelivr) |
| Icons / companions | `flutter_svg` |
| UI | Flutter `material_ui`, Arabic locale, RTL |

Fonts [Tajawal](https://fonts.google.com/specimen/Tajawal) and [El Messiri](https://fonts.google.com/specimen/El+Messiri) are bundled under the SIL Open Font License (see `assets/fonts/OFL-*.txt`).

## Run it

```bash
flutter pub get
flutter run            # pick an iOS simulator or a connected phone
flutter test           # points, storage and hadith API tests
```

Build an Android APK (needs the Android SDK):

```bash
flutter build apk --release
```

Build the website (output in `build/web`):

```bash
flutter build web
```

Regenerate the app icon after changing the logo:

```bash
flutter test tool/generate_icon_test.dart
```

## Project layout

```
lib/
  data/        points table, day record, adhkar text, self-review model
  services/    prayer times, hadith API
  state/       AppState (everything saved on the phone)
  screens/     today, quran, adhkar, hadith, progress, settings, self-review
  widgets/     shared UI pieces, companions, app mark
tool/          icon generator
docs/          screenshots
```

Point values are all in `lib/data/points.dart`. Adhkar texts are in `lib/data/content.dart`.

## Notes

- Have a qualified person review the adhkar texts and hadith sources before publishing.
- Some numbers in Sahih Muslim have no Arabic text in the source data. The app says so instead of showing an empty card.
- **Roadmap**: adhan/adhkar notifications, per-prayer minute offsets to match official calendars, and a friends' competition (phase 2).

## License

The app's code is under the [MIT License](LICENSE).

Third-party parts keep their own licenses:

- The Tajawal and El Messiri fonts are under the SIL Open Font License 1.1 (`assets/fonts/OFL-*.txt`).
- Hadith texts come from [hadith-api](https://github.com/fawazahmed0/hadith-api), which is public domain. They are downloaded at runtime and are not stored in this repository.
- The fiqh texts in `assets/fiqh/` are adapted from [OpenITI](https://openiti.org) under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) (non-commercial). See `assets/fiqh/LICENSE.md`.

