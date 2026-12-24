# Source-Code/ — PetFood Scanner

## Name of the App

- **App Name:** PetFood Scanner (`petfood_scanner`, `com.example.petfoodscanner`)
- **Version:** `1.0.0+1`
- **Target:** Android (offline-first) + Web preview

## Parameters

- **Species & Life Stages:** Dog / Cat; Puppy, Kitten, Adult, Senior, All life stages
- **Product Types:** Complete diet, Treat, Supplement, Unspecified
- **Parsed Fields:** Brand, name, ingredients, crude protein %, moisture %, crude fat %, crude fiber %, package weight (`g`/`kg`/`lb`/`oz`), price, currency (`₹`, `$`, `€`, `£`), adequacy statement
- **Computed Metrics:** Dry-matter protein % (only with valid protein + moisture), price per kg (only with valid weight + price)
- **Checks:** Separate Ingredient Check, Species Check, and Life-Stage & Adequacy Check (`pass`, `caution`, `fail`, `insufficientData`)
- **Shortlist:** Side-by-side comparison of up to 3 products with trade-offs and limitations

## Sequence of Coding

1. `lib/theme/app_theme.dart` — Material 3 light/dark design system
2. `lib/models/` — Data models and enums
3. `lib/data/` — Versioned `IngredientRuleLibrary` (`v2026.12.1`), `SampleCatalog`, `EducationContent`
4. `lib/services/` — `LabelParser`, `ConcernEngine`, `SuitabilityService`, `ComparisonService`, `OcrService`, `PreferencesService`
5. `lib/db/` — `AppRepository`, `SqliteRepository` (`sqflite`), `InMemoryRepository` fallback
6. `lib/state/app_state.dart` — `ChangeNotifier` app state
7. `lib/widgets/` — Reusable UI components
8. `lib/screens/` & `lib/app.dart` & `lib/main.dart` — 5-tab app shell and screens
9. `android/` — Permissions, `minSdk = 23`, ProGuard rules, Gradle compatibility settings
10. `test/` — Unit and widget tests (**13/13 passed**)

## Technical Aspects

- **Stack:** Flutter `3.50.4`, Dart `3.14.4`, `material_ui`, `provider`, `sqflite`, `shared_preferences`, `camera`, `image_picker`, `google_mlkit_text_recognition` (Latin script)
- **Android Build:** Gradle / AGP `9.3.1`, Kotlin `2.4.10`, OpenJDK `17`, `minSdk = 23`, R8 shrinking with ProGuard rules (`android/app/proguard-rules.pro`)
- **Privacy:** All pet profiles and food records are stored locally on-device with deletion controls and educational disclaimers

## Run & Build

```powershell
cd Source-Code
flutter pub get --offline
flutter analyze
flutter test
flutter build apk --release --android-skip-build-dependency-validation
```
