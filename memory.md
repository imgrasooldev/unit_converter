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

## Launch ki haalat (2026-12-17)

### Tayyar
- Signed `.aab` v1.0.0+1 (upload key se, `jarsigner` verified). targetSdk 36, minSdk 24 (Flutter default) — Play ki maujooda shart poori.
- Icon (512), feature graphic (1024×500), 4 phone screenshots, listing text — sab `store/`.
- Data safety / content rating / ads / target audience ke jawab `store/play-listing.md` mein.
- 10 tests pass, `flutter analyze` clean.
- Code GitHub par (signing key ke baghair).

### Launch se pehle baqi
1. **Asal phone par test** — abhi nahi hua (is PC par emulator nahi chalta). `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` phone par install kar ke chala lein.
2. **Privacy policy ka link** — `store/privacy-policy.html` Google Sites / GitHub Pages par host kar ke URL Play Console mein.
3. **Support email** — `store/play-listing.md` aur Play listing mein.
4. **Account ki qisam** — personal account Nov 2023 ke baad bana ho to production se pehle 12 testers ke saath 14 din closed testing lazmi; 1 Feb 2027 deadline ke liye foran shuru karni hogi. Purana / organization account ho to seedha production.
5. Play Console: nayi app → .aab upload → App content form → production (ya closed testing) → review (kuch ghante se kuch din).
6. Signing key (`android/upload-keystore.jks` + `android/key.properties`) ki backup.
