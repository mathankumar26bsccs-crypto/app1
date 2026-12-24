# PetFood Scanner

> **Educational Notice:** PetFood Scanner is an educational label-reading tool, **not veterinary advice**. It cannot diagnose allergies, verify ingredient sourcing/quality, or guarantee that any food is safe for your pet. Consult a qualified veterinarian for dietary or medical decisions.

## Name of the App

- **App Name:** PetFood Scanner
- **Package / Application ID:** `com.example.petfoodscanner`
- **Version:** `1.0.0+1`
- **Platform:** Android (primary target, offline-first) + Flutter Web preview support
- **APK Artifact:** `apk/PetFood-Scanner.apk` (`84,886,888` bytes / ~80.95 MB, debug-signed release build)

## Parameters

| Parameter | Description / Value |
| --- | --- |
| **Target Species** | Dog (`dog`) and Cat (`cat`) |
| **Life Stages** | `puppy`, `kitten`, `adult`, `senior`, `all` (auto-suggested from age in months, user-overridable) |
| **Product Types** | `completeDiet`, `treat`, `supplement`, `unknown` |
| **Nutrients Parsed** | Crude protein %, moisture %, crude fat %, crude fiber % |
| **Derived Metrics** | Dry-matter protein % (calculated only when valid protein and moisture exist: `moisture < 100`, `protein + moisture <= 100.5`); price per kg (calculated only when valid weight `> 0` and price `>= 0` exist) |
| **Weight Units Supported** | `g`, `kg`, `lb`, `oz` (normalized to grams) |
| **Currency Support** | `₹` (INR, default), `$` (USD), `€` (EUR), `£` (GBP) |
| **Ingredient Screening** | Word-boundary matching + verified synonyms against `IngredientRuleLibrary` (`v2026.12.1`) |
| **Sensitivity Tracking** | Owner-reported sensitivities (explicitly distinguished from veterinary diagnoses) |
| **Comparison Shortlist** | Up to 3 saved products side by side (trade-offs and missing-data limitations shown; no universal winner declared) |
| **Suitability Checks** | Three separate checks: **Ingredient Check**, **Species Check**, and **Life-Stage & Adequacy Check** (`pass`, `caution`, `fail`, `insufficientData`) |
| **Scan Sources** | `camera`, `gallery`, `manual`, `sample` (clearly labeled demo labels) |
| **Local Storage** | SQLite (`petfood_scanner.db`) + `shared_preferences` (in-memory fallback if SQLite unavailable) |
| **Android Permissions** | `CAMERA`, `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE` (maxSdkVersion 32) |
| **Min Android SDK** | API 23 (Android 6.0, required by Google ML Kit) |

## Sequence of Coding

1. **Repository Analysis & Environment Verification**
   - Inspected `Common-Template` layout, `IMPLEMENTATION_PLAN.md`, `pubspec.yaml`, and verified Flutter `3.50.4`, Dart `3.14.4`, OpenJDK `17.0.21.1`, and Git `2.56.1`.
2. **Design System & Data Models**
   - Built Material 3 light/dark theme (`lib/theme/app_theme.dart`).
   - Created enums and models (`lib/models/enums.dart`, `pet_profile.dart`, `pet_food_product.dart`, `ingredient_rule.dart`, `assessment_result.dart`, `scan_record.dart`).
3. **Reference Data & Domain Services**
   - Authored versioned `IngredientRuleLibrary` (`v2026.12.1`), `SampleCatalog`, and `EducationContent` (`lib/data/`).
   - Implemented `LabelParser`, `ConcernEngine`, `SuitabilityService`, `ComparisonService`, `OcrService` (ML Kit), and `PreferencesService` (`lib/services/`).
4. **Local Persistence & State Management**
   - Built `AppRepository`, `SqliteRepository` (`sqflite`), and `InMemoryRepository` fallback (`lib/db/`).
   - Created `AppState` (`ChangeNotifier`) to coordinate pets, products, compare shortlist (max 3), theme, currency, and JSON export (`lib/state/app_state.dart`).
5. **Reusable Widgets & UI Screens**
   - Built shared widgets: `StatusBadge`, `SeverityBadge`, `ConcernTile`, `ProductCard`, `EmptyState` (`lib/widgets/`).
   - Implemented 5-tab `NavigationBar` shell (`lib/app.dart`) and screens: `HomeScreen`, `ScanScreen`, `ScanReviewScreen`, `ProductDetailScreen`, `CompareScreen`, `HistoryScreen`, `SettingsScreen`, and `PetEditorSheet` (`lib/screens/`).
   - Wired app startup in `lib/main.dart`.
6. **Android Configuration**
   - Updated `android/app/src/main/AndroidManifest.xml` (app label & permissions).
   - Updated `android/app/build.gradle.kts` (`minSdk = 23`, ProGuard rules in `android/app/proguard-rules.pro` for unused non-Latin ML Kit scripts, disabled release `lintVital` for AGP 9.3.1 + JDK 17 compatibility).
   - Added `kotlin.incremental=false` in `android/gradle.properties` and disabled `lintVital` on subprojects in `android/build.gradle.kts`.
7. **Automated Testing & Static Analysis**
   - Added unit and widget tests (`test/label_parser_test.dart`, `test/concern_engine_test.dart`, `test/suitability_comparison_test.dart`, `test/widget_test.dart`).
   - Verified `flutter test` (**13/13 passed**) and resolved the single `depend_on_referenced_packages` info lint in `lib/db/app_database.dart`.
8. **Release APK Build & Documentation**
   - Built `Source-Code/build/app/outputs/flutter-apk/app-release.apk` and copied it to `apk/PetFood-Scanner.apk`.
   - Updated `README.md` and `CHANGELOG.md`.

## Technical Aspects

- **Framework & Language:** Flutter `3.50.4`, Dart `3.14.4` (using `package:material_ui/material_ui.dart` and Material 3)
- **State Management:** `provider` (`ChangeNotifierProvider`) with `AppState`
- **Local Database & Preferences:** `sqflite 2.4.8` (SQLite tables: `pets`, `products`, `scan_records`), `shared_preferences 2.5.6`, `InMemoryRepository` fallback
- **Camera & Image Input:** `camera 0.11.4` (`ResolutionPreset.high`, torch toggle, lifecycle handling) and `image_picker 1.2.4`
- **On-Device OCR:** `google_mlkit_text_recognition 0.14.0` (Latin script only; graceful unavailable fallback on unsupported platforms without inventing text)
- **Utilities:** `uuid 4.6.0`, `intl 0.20.3`, `image 4.3.0`, `path_provider 2.1.6`, `url_launcher 6.3.2`, `google_fonts 6.3.3`
- **Architecture Pattern:** Layered separation (`models/` → `data/` → `services/` → `db/` → `state/` → `widgets/` → `screens/`)
- **Safety & Privacy Design:** Offline-first local storage with no accounts or cloud sync; JSON preview export; full local data deletion controls; explicit educational disclaimer; never claims a food is completely safe based solely on ingredients
- **Build & Shrinking:** Gradle / AGP `9.3.1`, Kotlin `2.4.10`, OpenJDK `17.0.21.1`, R8 shrinking with ProGuard `-dontwarn` rules for unused non-Latin ML Kit scripts, icon tree-shaking (`MaterialIcons-Regular.otf` reduced by 99.5%)
- **Testing:** `flutter_test` unit + widget test suites (**13/13 passed**)
- **Known Limitations:**
  - Camera capture and ML Kit OCR require a physical Android/iOS device (not live-tested in this build environment).
  - ML Kit uses Latin script; non-Latin labels may require manual entry.
  - Sample demo labels included for first-run exploration are explicitly tagged as `Sample` / `Demo`.
  - Release APK uses Flutter's debug signing config; configure a production keystore before store distribution.

## Repository Layout

- `Source-Code/` — Complete Flutter application (`petfood_scanner`)
  - `lib/models/`, `lib/data/`, `lib/services/`, `lib/db/`, `lib/state/`, `lib/theme/`, `lib/screens/`, `lib/widgets/`
  - `test/` — Unit and widget tests
- `apk/PetFood-Scanner.apk` — Release Android APK
- `IMPLEMENTATION_PLAN.md` — Full implementation plan
- `CHANGELOG.md` — Commit-by-commit progression log

## Build & Verification Commands

From `Source-Code/`:

```powershell
$env:JAVA_HOME = 'C:\dev\jdk17'
$env:PATH = "C:\dev\jdk17\bin;C:\dev\flutter\bin;C:\dev\Android\Sdk\platform-tools;$env:PATH"
flutter analyze
flutter test
flutter build apk --release --android-skip-build-dependency-validation
```
