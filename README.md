# PetFood Scanner

An offline-first Android Flutter application that helps dog and cat owners scan pet food labels, identify potential ingredient concerns, and compare food products by protein (as-fed and dry-matter), price per kilogram, and age/life-stage suitability.

> **Educational Notice:** PetFood Scanner is an educational label-reading tool, **not veterinary advice**. It cannot diagnose allergies, verify ingredient sourcing/quality, or guarantee that any food is safe for your pet. Consult a qualified veterinarian for dietary or medical decisions.

## Repository Layout

This project preserves the `Common-Template` repository structure:

- `Source-Code/` — Complete Flutter application (`petfood_scanner`)
  - `lib/models/` — Data models (`PetProfile`, `PetFoodProduct`, `IngredientRule`, `ConcernMatch`, `SuitabilityAssessment`, `ScanRecord`, enums)
  - `lib/data/` — Versioned `IngredientRuleLibrary`, clearly labeled `SampleCatalog` demo labels, and `EducationContent`
  - `lib/services/` — `LabelParser`, `ConcernEngine`, `SuitabilityService`, `ComparisonService`, `OcrService` (ML Kit), `PreferencesService`
  - `lib/db/` — `AppRepository`, `SqliteRepository` (`sqflite`), and safe `InMemoryRepository` fallback
  - `lib/state/` — `AppState` (`ChangeNotifier`)
  - `lib/theme/` — Material 3 light & dark theme (`AppTheme`)
  - `lib/screens/` — `HomeScreen`, `ScanScreen`, `ScanReviewScreen`, `ProductDetailScreen`, `CompareScreen`, `HistoryScreen`, `SettingsScreen`, `PetEditorSheet`
  - `lib/widgets/` — `StatusBadge`, `SeverityBadge`, `ConcernTile`, `ProductCard`, `EmptyState`
  - `test/` — Unit and widget tests
- `apk/PetFood-Scanner.apk` — Release Android APK (when built)
- `IMPLEMENTATION_PLAN.md` — Full implementation plan

## Implemented Features

- **Material 3 UI & Navigation**: 5-tab navigation bar (`Home`, `Scan`, `Compare`, `History`, `Settings`) with light, dark, and system theme support.
- **Pet Profiles**: Create, edit, switch, and delete dog or cat profiles with age (auto-suggests life stage), life stage override, and owner-reported ingredient sensitivities (clearly distinguished from veterinary diagnoses).
- **Camera Scanning & OCR**: Android camera preview with label framing guide, torch toggle, gallery image upload, and on-device Latin OCR via `google_mlkit_text_recognition`. Graceful fallback to manual entry when camera/OCR is unavailable or denied.
- **Ingredient Parsing & Review**: Parses ingredients (respecting nested parentheses), guaranteed analysis (crude protein, moisture, fat, fiber), package weight (`g`, `kg`, `lb`, `oz`), price, species, life stages, adequacy statement, and product type (`completeDiet`, `treat`, `supplement`). Flags missing/ambiguous fields without inventing data.
- **Versioned Ingredient Reference Library (`v2026.12.1`)**: Cites publicly published guidance (FDA, ASPCA, AAFCO, WSAVA) with review dates, evidence strength, species-specific rules, and explicit `Demo reference` badges where contextual notes are used.
- **Nuanced Warning Engine**: Distinguishes known hazards, owner-reported sensitivities, species-specific rules (e.g., xylitol for dogs, propylene glycol for cats), and uncertain items. Benign nutrients (e.g., vitamin E / mixed tocopherols, taurine) are not falsely flagged.
- **Explainable Suitability Assessment**: Separate **Ingredient Check**, **Species Check**, and **Life-Stage & Adequacy Check** with plain-English explanations, missing-data gaps, and never claiming a food is "completely safe".
- **Side-by-Side Comparison (up to 3 products)**: Compares as-fed protein, dry-matter protein (only when valid moisture exists), price per kg, life-stage fit, and concern counts. Highlights trade-offs and limitations (moisture spread, mixed currencies, missing values) instead of declaring one product universally best.
- **Saved History**: Search, species/concern filters, sort by newest / protein % / price per kg, edit, delete, and local-only storage.
- **Nutrition Education & Privacy**: Built-in educational guide, local-only data storage notice, JSON preview export, and full local deletion controls.

## Verification & Testing

From `Source-Code/`:

```powershell
$env:JAVA_HOME = 'C:\dev\jdk17'
$env:PATH = "C:\dev\jdk17\bin;C:\dev\flutter\bin;C:\dev\Android\Sdk\platform-tools;$env:PATH"
flutter analyze
flutter test
flutter build apk --release
```

Latest automated test run: **13/13 tests passed** (`concern_engine_test.dart`, `label_parser_test.dart`, `suitability_comparison_test.dart`, `widget_test.dart`).

## Limitations

- On-device ML Kit OCR and camera capture require a physical Android/iOS device (not live-tested in this build environment).
- ML Kit uses Latin script; non-Latin ingredient labels may require manual entry.
- Sample demo labels included for first-run exploration are explicitly tagged as `Sample` / `Demo`.
- Release APK uses Flutter's debug signing config; configure a production keystore before store distribution.
