# Unit Converter — memory

Har naye session / developer ke liye: kaam shuru karne se pehle ye parh lein.
Aakhri update: 2026-12-17 — v1.0.0+1 tayyar, Play Console par upload baqi.

## Ye kya hai
- Simple offline Unit Converter (Android, Flutter). Maqsad: Play Console account dormant na ho, is liye **1 Feb 2027 se pehle** Play par app publish karni hai.
- Owner ki shart: sab se simple, Play ke sawal kam se kam → koi internet, permission, login, ads, analytics ya data collection nahi. Koi extra package nahi (sirf `material_ui`).
- Repo: GitHub `imgrasooldev/unit_converter` (main). Push = sirf GitHub; koi deploy nahi.
- Flutter 3.50.1 / Dart 3.14, `package:material_ui` (flutter/material ki jagah).
- Package / applicationId: `com.simpleunits.unit_converter`. App naam: "Unit Converter".

## Dhaancha
- `lib/units.dart`: `Unit` (factor + offset, base unit ke zariye convert), `Category`, `categories` list, `convert()`, `formatNumber()` (10 significant digits, trailing zeros nahi).
- `lib/main.dart`: ek hi screen — category chips, value, From/To, swap, result card (copy), "All … units" list, About dialog.
- 10 categories: Length, Weight (Tola/Seer/Maund bhi), Temperature, Area, Volume, Speed, Time, Data (1024 base), Pressure, Energy.
- Naya unit: `units.dart` mein us category ki list mein ek `Unit(...)` line. Test khud round-trip check karta hai.

## Tests
- `flutter test` → `test/units_test.dart` (conversion, round-trip, format) + `test/converter_screen_test.dart` (UI). 10 tests pass.
- Store screenshots: `flutter test tool/screenshots_test.dart --update-goldens` (pehle `FLUTTER_ROOT` env set karein; Roboto/MaterialIcons Flutter cache se load hote hain). Output `store/screenshot-*.png` (1080×2340).
- Is PC par emulator nahi chalta (hypervisor driver install nahi). Asal phone par abhi test nahi hua.

## Icon / store
- Icons: `android/app/src/main/res/mipmap-*` (legacy + adaptive foreground), `mipmap-anydpi-v26/ic_launcher.xml`, background `#00897B` (`values/colors.xml`). Pillow script se bane (repo mein nahi).
- `store/`: `icon-512.png`, `feature-graphic-1024x500.png`, 4 screenshots, `privacy-policy.html`, `play-listing.md` (listing text + Data safety / content rating ke jawab).

## Signing / release
- Upload key: `android/upload-keystore.jks`, password `android/key.properties` mein. **Dono git mein nahi** (gitignore) — sirf owner ke PC par; backup owner ke zimme. Gum hui to update nahi de sakte (Play App Signing se upload key reset karwani paregi).
- Build: `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`. Har update par `pubspec.yaml` mein version code (+N) barhayein.

## Baqi kaam (owner)
- `privacy-policy.html` kahin host karna (Google Sites / GitHub Pages) aur link Play Console mein dena.
- `play-listing.md` mein support email.
- Play Console: nayi app, .aab upload, production publish. Agar personal account Nov 2023 ke baad bana hai to pehle 12 testers / 14 din closed testing zaroori.
