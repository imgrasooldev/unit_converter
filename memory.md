# Unit Converter — memory

Har naye session / developer ke liye: kaam shuru karne se pehle ye parh lein.
Aakhri update: 2026-12-17 — v1.2.0+3: Currency + Weather (internet), Pakistani tools, polish. Signed .aab abhi nahi bana (key doosre PC par); Play upload baqi.

## Ye kya hai
- Simple offline Unit Converter (Android, Flutter). Maqsad: Play Console account dormant na ho, is liye **1 Feb 2027 se pehle** Play par app publish karni hai.
- Owner ki shart: Play par koi naya sawal na aaye → koi login, ads, analytics, location ya data collection nahi.
- 2026-12-17 owner: weather + currency chahiye. Is liye sirf INTERNET permission (normal, sawal nahi). Weather: shehar app ki apni list (`lib/weather.dart` `cities`) se, sirf us ki fixed coordinates Open-Meteo ko; GPS nahi. Currency: open.er-api.com (USD base, PKR shamil), koi user data nahi. Dono ka aakhri data prefs mein (offline). BMI tool hata diya (Play Health declaration se bachne ke liye).
- 2026-12-17 owner: UI "old school" tha → professional Indigo design, aur zyada features (Pakistani units, search/favorites/history, smart input + share, roz ke tools). Is ke liye `shared_preferences` package mana (favorites/history/settings sirf phone par; permission nahi). Share ke liye package nahi — `MainActivity.kt` mein `unit_converter/share` MethodChannel.
- Repo: GitHub `imgrasooldev/unit_converter` (main). Push = sirf GitHub; koi deploy nahi.
- Flutter 3.50.1 / Dart 3.14, `package:material_ui` (flutter/material ki jagah).
- Package / applicationId: `com.simpleunits.unit_converter`. App naam: "Unit Converter".

## Dhaancha
- `lib/units.dart`: `Unit` (factor + offset; `Unit.inverse` L/100km ke liye), `Category`, `categories`, `convert()`, `formatNumber(decimals, grouping)`.
- `lib/expression.dart`: keypad ka hisaab (`2+3×4`, `( )`, `%`); adhoora likha bhi live chalta hai.
- `lib/app_state.dart`: `AppState` (ChangeNotifier + `AppScope`) — converter, keypad, favorites, history (sirf user ki badli conversion; category/tab/unit badalne ya app band hone par), settings; sab `shared_preferences` mein.
- `lib/theme.dart`: Indigo `Brand` rang + light/dark theme. `lib/main.dart`: 5 tab (Convert, Currency, Weather, Tools, Settings; `HomeTab`); Saved (favorites/history) converter header ke bookmark button se. Chhupe tabs `TickerMode` se band. Text scale max 1.15.
- `lib/net.dart` (`fetchJson`, `JsonFetcher` — tests mein `test/fake_network.dart`), `lib/currency.dart` (`CurrencyRates`), `lib/weather.dart` (`WeatherStore`, `cities`).
- `lib/screens/`: converter (gradient header, swap, copy/share, chips, all-units list, keypad jo chhup sakta hai), search, saved, tools (Pakistan: Gold price, Land area, Zakat, Fuel cost, Loan installment; Everyday: Percentage, Discount, Bill split, Age, Date difference, Number base — hisaab `lib/tools.dart`), settings (theme, decimals, separator, vibration, clear history).
- 15 categories, ~116 units: + Power, Fuel, Angle, Force, Frequency; Marla (225/272.25), Kanal, Murabba, Masha, Ratti, Chatank, Pao waghaira.
- Naya unit: `units.dart` mein us category ki list mein ek `Unit(...)` line. Test khud round-trip check karta hai.

## Tests
- `flutter test` → `test/units_test.dart` (conversion, round-trip, format) + `test/converter_screen_test.dart` (UI). + `expression_test`, `tools_test`, `online_test`. 47 tests pass, analyze clean.
- Store screenshots: `flutter test tool/screenshots_test.dart --update-goldens` (pehle `FLUTTER_ROOT` env set karein; Roboto/MaterialIcons Flutter cache se load hote hain). Output `store/screenshot-*.png` (1080×2340).
- Is PC par emulator nahi chalta. Asal phone: TECNO CL6 (Android 16) par USB se `flutter install` — chal gaya (2026-12-17).
- DK laptop par global Flutter 3.44 hai (DK app ke liye) — is app ke liye alag SDK `D:/flutter-3.50` (3.50.1). Windows par Kotlin cache masla → `android/gradle.properties` mein `kotlin.incremental=false`.

## Icon / store
- Icons: `android/app/src/main/res/mipmap-*` (legacy + adaptive foreground), `mipmap-anydpi-v26/ic_launcher.xml`, background `#3C3489` Indigo (`values/colors.xml`); legacy png aur `store/icon-512.png` Indigo mein recolor. Feature graphic Indigo (Pillow se, 2026-12-17). Splash Indigo (`launch_background.xml`, `values-v31`).
- `store/`: `icon-512.png`, `feature-graphic-1024x500.png`, 4 screenshots, `privacy-policy.html`, `play-listing.md` (listing text + Data safety / content rating ke jawab).

## Signing / release
- Upload key: `android/upload-keystore.jks`, password `android/key.properties` mein. **Dono git mein nahi** (gitignore) — sirf owner ke PC par; backup owner ke zimme. Gum hui to update nahi de sakte (Play App Signing se upload key reset karwani paregi).
- Build: `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`. Har update par `pubspec.yaml` mein version code (+N) barhayein.

## Launch ki haalat (2026-12-17)

### Tayyar
- Purana signed `.aab` v1.0.0+1 bana tha (doosre PC par). **v1.1.0+2 ka .aab abhi nahi bana** — signing key doosre PC par hai, wahin `flutter build appbundle --release`. targetSdk 36, minSdk 24 (Flutter default) — Play ki maujooda shart poori.
- Icon (512), feature graphic, screenshots (1-length, 2-land, 4-weather, 5-tools, 6-dark; currency ka phone se lena), listing text + privacy policy (internet wala) — sab `store/`.
- Data safety / content rating / ads / target audience ke jawab `store/play-listing.md` mein.
- 47 tests pass, `flutter analyze` clean.
- Code GitHub par (signing key ke baghair).

### Launch se pehle baqi
1. **Asal phone par test** — v1.1.0 debug TECNO CL6 par chala; owner ki taraf se poora haath se test baqi.
2. **Privacy policy ka link** — `store/privacy-policy.html` Google Sites / GitHub Pages par host kar ke URL Play Console mein.
3. **Support email** — `store/play-listing.md` aur Play listing mein.
4. **Account ki qisam** — personal account Nov 2023 ke baad bana ho to production se pehle 12 testers ke saath 14 din closed testing lazmi; 1 Feb 2027 deadline ke liye foran shuru karni hogi. Purana / organization account ho to seedha production.
5. Play Console: nayi app → .aab upload → App content form → production (ya closed testing) → review (kuch ghante se kuch din).
6. Signing key (`android/upload-keystore.jks` + `android/key.properties`) ki backup.
