# IMPLEMENTATION_PLAN.md — PetFood Scanner (Complete)

## 1. Goal & Scope

**App name:** PetFood Scanner
**Package / applicationId:** `com.example.petfoodscanner`
**Platforms:** Android (primary target) + Web (preview/verification via Chrome)
**Statement:** An offline-first Android app that helps dog and cat owners scan pet food labels, identify ingredient concerns, and compare food products by protein, price, and age suitability.
**Outcome:** Open the app, select a pet, point the camera at a food label (or paste/type label text), and immediately see crude protein, price per kg, life-stage suitability, and flagged ingredient concerns; save scans to history and compare up to three products side by side without an account or internet connection.

**Non-goals:** no login/accounts, no cloud sync, no live product database or barcode API, no veterinary diagnosis (informational guidance with an explicit disclaimer).

**Environment constraints (from Step 1 audit):**
- Flutter 3.50.4 / Dart 3.14.4 at `C:\dev\flutter\bin`; JDK 17 at `C:\dev\jdk17` (set `JAVA_HOME` + `PATH` for commands).
- `pub.dev`, `maven.google.com`, and `github.com` are unreachable → use `flutter pub get --offline` with versions from the local pub cache; Gradle/Android dependencies may fail to resolve offline (report plainly if so).
- Chrome available for web preview; no Android device attached at audit time → Android camera/OCR is implemented and statically verified, exercised on a real device when one is connected.

---

## 2. UI Design

**System:** Material 3 (`useMaterial3: true`), light + dark themes via `ThemeMode.system` with an in-app override saved in preferences. Seed color: deep pet-nutrition green (`#2E7D5B`) with warm amber accent for warnings. Surface tones follow M3 tonal elevation; severity colors: low = green, medium = amber, high = red (always paired with text/icons, never color alone). Typography: `google_fonts` (e.g., Plus Jakarta Sans / Outfit) with system font fallback so offline runs never fail.

**Navigation:** Material 3 `NavigationBar` with 4 destinations — `Scan`, `History`, `Compare`, `Pets` — plus pushed detail/edit routes (`ProductDetailScreen`, `ScanReviewScreen`, `PetEditorScreen`). FAB on History ("Add label manually") and Compare ("Clear shortlist").

| Screen | Layout & key widgets | States |
|---|---|---|
| `ScanScreen` | App bar with active pet chip; 4:3 camera preview with label guide frame + torch button (Android); primary "Capture label" button; secondary "Choose image" and "Paste label text" buttons; "Try a sample label" for first-run demo | Requesting permission, camera unavailable, capturing, OCR running, OCR unavailable (web/manual fallback) |
| `ScanReviewScreen` | Editable fields: brand, product name, crude protein %, price, pack weight, species, life stages, ingredients text; live concern chips; "Save to history" / "Add to compare" | Validation errors, unsaved-changes guard |
| `HistoryScreen` | Search field, filter chips (species, life stage, has concerns), sort (newest / protein / price per kg), `ListView` of `ProductCard` (thumbnail, name, protein %, price/kg, suitability badge, concern count), select-to-compare checkbox (max 3) | Empty state with CTA to Scan, filter-no-match state, delete confirmation |
| `ProductDetailScreen` | Hero header + image; stats row (protein %, price, price/kg, life-stage suitability vs active pet); "Ingredient Concerns" section grouped by severity with plain-English reasons; full ingredient list; source & scanned date; Edit / Delete / Compare actions | Missing-data placeholders ("Protein not found — edit") |
| `CompareScreen` | Active pet summary header; up to 3 columns of selected products; aligned comparison rows: protein %, price, price/kg, age suitability, concern count by severity, key concerns; best-value / highest-protein / best-suitability highlights; "Remove" per column; "Compare another" CTA | 0 selected (empty state), 1 selected (single-product view), >3 prevented with message |
| `PetsScreen` | List of pet profile cards (avatar, name, species, life stage, allergy notes), active pet indicator, "Add pet" FAB, edit/delete/activate actions, currency selector, theme mode selector, data management (export JSON / clear history), informational disclaimer | No pets (prompts to create one), delete confirmation |

**UX details:** minimum 48×48 dp touch targets, semantic labels for screen readers, snackbars with undo where practical, no blocking dialogs for routine actions, consistent empty/error illustrations built with icons (no bundled binary assets needed), responsive two-column layout on wide Chrome windows.

**Screenshots (one per milestone, real Chrome capture at `--web-port=8080`):**
`01-home.png`, `02-history.png`, `03-scan.png`, `04-product-detail.png`, `05-compare.png`, `06-pets-dark-mode.png` in `assets/screenshots/`.

---

## 3. Pet Profiles

**Model (`PetProfile`):** `id` (uuid), `name`, `species` (`dog` | `cat`), `birthDate` / `ageMonths` (optional), `lifeStage` (`puppy` | `kitten` | `adult` | `senior` | `all`), `weightKg` (optional), `allergyNotes` (`String`), `isActive` (`bool`), `createdAt`, `updatedAt`.

**Behavior:**
- Multiple profiles supported; exactly one marked active (switching clears the previous active flag in a single DB transaction).
- Age entry (months/years) suggests a life stage (dog: puppy <12m, adult 1–7y, senior 7y+; cat: kitten <12m, adult 1–10y, senior 10y+) but the user can override.
- Suitability evaluation uses the active pet by default; Compare and ProductDetail show a suitability badge with reason:
  - `Excellent` — species matches and life stage explicitly listed.
  - `Suitable` — species matches and product is `all` life stages.
  - `Not suitable` — species mismatch or life stage excluded.
  - `Unknown` — product label lacks species/stage info.
- Allergy notes are user-facing reminders shown alongside concern results (not auto-diagnosis).
- Persistence: `pets` table in `sqflite`; `active_pet_id`, `currency_symbol`, `theme_mode` in `shared_preferences`.
- Default first-run state: no pet created; prompt to create one, with an optional "Use generic adult dog" quick start so core flows remain usable.

---

## 4. Camera Scanning

**Android:** `camera` plugin (`0.11.4`). `CameraController` initialized with `ResolutionPreset.high`, `enableAudio: false`; display `CameraPreview` inside an AspectRatio with a translucent label guide overlay ("Fill the ingredients + guaranteed analysis panel"). Torch toggle when `value.isTorchSupported`, tap-to-focus where supported, pause/resume controller on widget lifecycle, dispose on unmount. Runtime `CAMERA` permission requested via `CameraController` with a clear denied-state message and deep-link to app settings (`url_launcher` optional) if permanently denied.

**Capture flow:**
1. `takePicture()` → `XFile`.
2. Compress/rotate via `image` package if needed, store in app documents dir (`path_provider`), keep path in `scan_records`/`products`.
3. Pass captured file to `OcrService` (Android only).
4. On failure, offer manual typing/pasting without losing the captured image.

**Alternatives / fallback:**
- `image_picker` (gallery) for users who already have a label photo.
- Manual label text paste/type on all platforms, including Chrome/web preview (documented honestly as the web fallback).
- Clearly labeled sample labels (`data/sample_catalog.dart`) for first-run demonstration; never presented as real scan results.

---

## 5. OCR

**Android implementation:** `google_mlkit_text_recognition` (`0.14.0`, Latin script). `TextRecognizer(script: TextRecognitionScript.latin).processImage(InputImage.fromFilePath(path))`, concatenate recognized `TextBlock`/`Line`/`Element` text in reading order, return `{text, blockCount, confidenceHint}`. Dispose recognizer on screen dispose.

**Robustness rules:**
- Check `kIsWeb` and platform before invoking ML Kit; on web or unsupported platforms return `OcrResult.unavailable(reason)` — never fake recognized text.
- Detect common OCR noise (e.g., `0`/`O`, `%` spacing, line breaks mid-word) and normalize whitespace before parsing; expose raw + normalized text for user correction.
- First-use model download on Android requires network; show a one-line notice and still allow manual entry when offline.
- Persist `labelText`, `source` (`camera` | `image` | `manual` | `sample`), and `ocrAvailable` in the product/scan record so provenance is always visible.
- `ScanReviewScreen` always lets the user correct parsed fields before saving.

---

## 6. Ingredient Analysis

**`LabelParser` (pure Dart, fully unit-testable):**
- Crude protein: regex over `Crude Protein (min) ... 28%`, also `Protein 28%`, normalized to `double` percent.
- Ingredients: text after `Ingredients:` / `Composition:` up to `Guaranteed Analysis` / `Feeding Guide`, split on commas/semicolons, trim and normalize.
- Price & weight: parse currency amount + `g`/`kg`/`lb`/`oz`, convert to `pricePerKg = price / weightKg`; return `null` when absent (never assume).
- Brand/name hints: first non-empty lines; always user-editable.
- Species/life stage hints from phrases like `for adult dogs`, `kitten`, `all life stages`; default `Unknown` if ambiguous.

**`ConcernEngine` + `data/ingredient_rules.dart` (offline dictionary):**
- Rule fields: `id`, `name`, `keywords` (case-insensitive phrase matching), `severity` (`low` | `medium` | `high`), `category` (`allergen` | `additive` | `filler` | `byproduct` | `ambiguous` | `nutritional`), `reason` (plain English), `appliesTo` (`dog` | `cat` | `both`).
- Example rule areas: named allergens (chicken, beef, fish, dairy, grain, soy), artificial colors/flavors/preservatives (BHA/BHT, propyl gallate, artificial dye numbers), generic by-products / "animal fat" / "meat meal" without species, high-filler corn/wheat/soy as primary ingredients, propylene glycol (cat-specific), unspecified "natural flavor", taurine adequacy note for cats.
- Match each ingredient against rules, deduplicate by rule id, sort high → medium → low, produce a `ConcernMatch(ingredient, rule, severity)` list plus a summary count.
- Display an always-visible disclaimer: "Heuristic guidance only; not veterinary advice. Always check with your vet for medical conditions."

**Age suitability:** computed from active `PetProfile` and product's `species` + `lifeStages` as defined in §3; shown on History cards, ProductDetail, and Compare.

---

## 7. Food Comparison

- Shortlist stored in `shared_preferences` (`compare_product_ids`, max 3) and loaded via `AppState`.
- Selection from History (`ProductCard` toggle) and from `ProductDetail` / `ScanReviewScreen` ("Add to compare"); attempting a 4th shows a snackbar.
- `ComparisonService` builds rows for each product: brand/name, species, life stages, crude protein %, price, price/kg, suitability vs active pet (badge + reason), concern totals by severity, and top 2 concern names.
- Highlights: highest protein %, lowest price/kg, best suitability match (only when a clear winner exists; ties are shown as "Tied" with no invented ranking).
- Missing values render as `—` and are excluded from winner calculation.
- Actions: remove individual product, clear all, open product detail, reorder by selection order.

---

## 8. History

- `products` table is the saved scan history; `scan_records` stores per-scan metadata (`scannedAt`, `ocrAvailable`, `source`, `imagePath`, `rawLabelText`) linked by `productId`.
- Search across brand, name, and ingredients; filter by species, life stage, and "has concerns"; sort by newest, protein %, or price/kg.
- Duplicate handling: saving the same brand+name+protein+price warns "Already in history — update existing or save as new?" instead of silently creating duplicates.
- Actions: view detail, edit parsed fields, add/remove from Compare, delete single item (confirm), clear all history (confirm).
- Optional JSON export of products + pet profiles to app documents dir (offline, no sharing permission required).

---

## 9. Architecture, Data & Folder Structure

```
Source-Code/
├── pubspec.yaml                  # offline-pinned dependencies
├── analysis_options.yaml         # flutter_lints
├── android/                      # applicationId com.example.petfoodscanner, minSdk >= 23
├── web/
├── test/
│   ├── label_parser_test.dart
│   ├── concern_engine_test.dart
│   ├── suitability_comparison_test.dart
│   ├── fake_repository.dart      # in-memory repository for widget tests
│   └── widget_test.dart
└── lib/
    ├── main.dart                 # DB init, PreferencesService, ChangeNotifierProvider
    ├── app.dart                  # MaterialApp, ThemeMode, NavigationBar shell
    ├── theme/app_theme.dart
    ├── models/
    │   ├── pet_food_product.dart # + ScanSource enum, Suitability enum
    │   ├── ingredient_concern.dart
    │   ├── pet_profile.dart
    │   └── scan_record.dart
    ├── data/
    │   ├── ingredient_rules.dart
    │   └── sample_catalog.dart
    ├── db/
    │   ├── app_database.dart     # sqflite open/CRUD + transactions
    │   └── repository.dart       # abstract Repository + SqliteRepository
    ├── services/
    │   ├── preferences_service.dart
    │   ├── ocr_service.dart      # Android ML Kit + kIsWeb fallback
    │   ├── label_parser.dart
    │   ├── concern_engine.dart
    │   ├── comparison_service.dart
    │   └── suitability_service.dart
    ├── state/app_state.dart      # ChangeNotifier: pets, products, shortlist, theme
    ├── screens/
    │   ├── scan_screen.dart
    │   ├── scan_review_screen.dart
    │   ├── history_screen.dart
    │   ├── product_detail_screen.dart
    │   ├── compare_screen.dart
    │   └── pets_screen.dart
    └── widgets/
        ├── concern_chip.dart
        ├── product_card.dart
        ├── comparison_table.dart
        ├── suitability_badge.dart
        ├── pet_card.dart
        └── empty_state.dart
```

**Dependencies (versions available in local pub cache):**
`flutter` SDK, `provider 6.1.5+1`, `sqflite 2.4.8`, `shared_preferences 2.5.6`, `path_provider 2.1.6`, `camera 0.11.4`, `image_picker 1.2.4`, `google_mlkit_text_recognition 0.14.0`, `google_fonts 6.3.3`, `flutter_staggered_grid_view 0.7.0`, `uuid 4.6.0`, `intl 0.20.3`, `image 4.3.0`, `url_launcher 6.3.2`.
**Dev:** `flutter_test`, `flutter_lints 6.0.0`.
Install with `flutter pub get --offline`.

---

## 10. Testing Strategy

| Layer | What is tested | Approach |
|---|---|---|
| Unit — `LabelParser` | protein %, ingredients list, price/weight conversion (g, kg, lb, oz), messy OCR whitespace, missing fields → `null` | Pure Dart tests with representative real-style label strings |
| Unit — `ConcernEngine` | keyword matching, severity ordering, deduplication, species-specific rules, unknown ingredients | Pure Dart tests over seeded rule dictionary |
| Unit — `SuitabilityService` | dog/cat × life-stage matrix, unknown data, active pet switching | Pure Dart tests |
| Unit — `ComparisonService` | protein/price best-values, ties, missing values, 1–3 products | Pure Dart tests |
| Widget / state | NavigationBar tabs, pet creation/activation, shortlist limit of 3, filter chips, empty states, theme toggle, ScanReview validation | `flutter test` with `FakeRepository` injected via Provider (no real SQLite plugin dependency in tests) |
| Static analysis | 0 errors, 0 warnings | `flutter analyze` at every milestone |
| Manual / device | Android camera permission, torch, capture → OCR → review → save; airplane mode offline flow; light/dark | Checklist run when an Android device is attached (none at audit time) |

`flutter test` and `flutter analyze` results are pasted verbatim at every milestone; failures are fixed before the checkpoint. No test results are invented.

---

## 11. APK / AAB Generation (Step 5)

1. Verify Android config in `Source-Code/android/app/build.gradle`: `applicationId "com.example.petfoodscanner"`, `minSdkVersion 23` (ML Kit), `targetSdkVersion` from Flutter template, `versionCode 1`, `versionName "1.0.0"`.
2. Run with environment prepared (not on PATH by default):
   ```powershell
   $env:JAVA_HOME = 'C:\dev\jdk17'
   $env:PATH = "C:\dev\jdk17\bin;C:\dev\flutter\bin;C:\dev\Android\Sdk\platform-tools;$env:PATH"
   cd Source-Code
   flutter pub get --offline
   flutter analyze
   flutter test
   flutter build apk --release
   flutter build appbundle --release
   ```
3. Copy artifacts into `apk/` (generated, **not committed** by default):
   - `build/app/outputs/flutter-apk/app-release.apk` → `apk/petfood-scanner-1.0.0.apk`
   - `build/app/outputs/bundle/release/app-release.aab` → `apk/petfood-scanner-1.0.0.aab`
4. Report both file sizes; note that release builds use Flutter's debug signing config and need a production keystore before store publishing.
5. If an Android device is connected: `adb install -r apk/petfood-scanner-1.0.0.apk` for a smoke check.
6. **Known risk:** Gradle/Maven artifacts are not cached and `maven.google.com` is unreachable, so Android builds may fail offline. If so, report the exact error plainly rather than fabricating an APK; web build/preview remains verifiable.

---

## 12. Milestones, Screenshots & Verification

| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| **M1** | `flutter create` scaffold, Material 3 light/dark theme, 4-tab `NavigationBar` shell, `PetProfile` CRUD + active pet + preferences | `01-home.png` | `flutter analyze`, `flutter test` (nav + pet state) |
| **M2** | `sqflite` schema + `Repository`, seeded `ingredient_rules.dart`, `LabelParser`, `ConcernEngine`, `SuitabilityService`, `ComparisonService` + unit tests | `02-history.png` | `flutter analyze`, `flutter test` (all domain suites) |
| **M3** | `ScanScreen` (camera + permissions + torch + gallery + manual/sample fallback), `OcrService`, `ScanReviewScreen` with editable parsed fields | `03-scan.png` | `flutter analyze`, `flutter test` (scan fallback + review) |
| **M4** | `HistoryScreen` (search/filter/sort/delete), `ProductDetailScreen` (protein, price/kg, suitability, concerns + disclaimer) | `04-product-detail.png` | `flutter analyze`, `flutter test` (history/detail widgets) |
| **M5** | `CompareScreen` (up to 3 products, protein / price / price/kg / suitability / concerns matrix + highlights) | `05-compare.png` | `flutter analyze`, `flutter test` (compare widget) |
| **M6** | `PetsScreen` full profile management, JSON export, dark-mode pass, empty/error states, accessibility polish, final checks + APK/AAB | `06-pets-dark-mode.png` | `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release` |

Each milestone follows `PROMPT.md`: implement → paste real `flutter analyze` + `flutter test` output → one real Chrome screenshot → list changed files and ask `"Commit these files?"` → 2 commits (change + `docs(changelog)` with screenshot reference) only after user approval. Target 20 commits across the 10 checkpoints (Step 1 audit, Step 2/3 plan, Step 3 skeleton, M1–M6, Step 5 final).

---

## 13. Risks / Open Questions

1. **Offline dependency resolution:** pub cache covers all Dart packages, but Gradle/Maven dependencies may be missing → Android build could fail until network is restored.
2. **No attached Android device:** camera/ML Kit OCR cannot be live-tested here; Chrome screenshots will show the real manual/sample fallback, never simulated OCR.
3. **ML Kit first-run model download** needs network on device; offline manual entry still works.
4. **Label format variance:** heuristics need manual review; all parsed fields remain editable and provenance is stored.
5. **Concern rule accuracy:** informational only, not veterinary advice; rule dictionary is transparent and editable in code.
6. **Confirm before proceeding:** approve this plan, confirm default currency symbol (e.g., `₹` / `$`), confirm sample labels are acceptable for first-run demo, and confirm the two-commit workflow before any commits.
