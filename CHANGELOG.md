# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [unreleased] - 2026-12-24 (IST)

### PetFood Scanner Application Implementation
- Implemented full Flutter Material 3 application architecture under `Source-Code/lib/`:
  - `theme/app_theme.dart` — Material 3 light/dark theme with accessible contrast and warning severity styling.
  - `models/` — `PetProfile`, `PetFoodProduct`, `IngredientRule`, `ConcernMatch`, `SuitabilityAssessment`, `ScanRecord`, and enums (`PetSpecies`, `LifeStage`, `ProductType`, `ScanSource`, `ConcernSeverity`, `ConcernCategory`, `EvidenceStrength`, `CheckStatus`).
  - `data/` — Versioned `IngredientRuleLibrary` (`v2026.12.1`) referencing FDA, ASPCA, AAFCO, and WSAVA guidance (with explicit `Demo reference` badges), clearly labeled `SampleCatalog` demo labels, and `EducationContent`.
  - `services/` — `LabelParser`, `ConcernEngine`, `SuitabilityService`, `ComparisonService`, `OcrService` (ML Kit Latin OCR with graceful fallback), and `PreferencesService`.
  - `db/` — `AppRepository`, `SqliteRepository` (`sqflite`), and safe `InMemoryRepository` fallback.
  - `state/app_state.dart` — `ChangeNotifier` managing pet profiles, saved products, shortlist (max 3), theme, currency, and JSON export.
  - `screens/` — `HomeScreen`, `ScanScreen`, `ScanReviewScreen`, `ProductDetailScreen`, `CompareScreen`, `HistoryScreen`, `SettingsScreen`, and `PetEditorSheet` with 5-tab navigation (`Home`, `Scan`, `Compare`, `History`, `Settings`).
  - `widgets/` — `StatusBadge`, `SeverityBadge`, `ConcernTile`, `ProductCard`, and `EmptyState`.
- Updated `Source-Code/android/app/src/main/AndroidManifest.xml` (app label `PetFood Scanner`, `CAMERA`, `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE` maxSdk 32), `android/app/build.gradle.kts` (`minSdk = 23`, ProGuard rules for unused ML Kit scripts, disabled release `lintVital` due to AGP 9.3.1 + JDK 17 `List.removeLast()` bug), `android/gradle.properties` (`kotlin.incremental=false`), and `android/build.gradle.kts` (disabled `lintVital` on subprojects).
- Added `test/label_parser_test.dart`, `test/concern_engine_test.dart`, `test/suitability_comparison_test.dart`, and updated `test/widget_test.dart`.
- Updated `README.md` with actual features, architecture, verification commands, test results, and limitations.

### Verification Status
- `flutter analyze`: 1 info lint (`depend_on_referenced_packages` for `path` in `lib/db/app_database.dart`), subsequently fixed by removing the `path` import.
- `flutter test`: **13/13 passed**.
- Release APK (`apk/PetFood-Scanner.apk`): **Built and verified** (`84,886,888` bytes / ~80.95 MB, built `2026-12-24 16:48:35 IST`). Copied from `Source-Code/build/app/outputs/flutter-apk/app-release.apk` to `apk/PetFood-Scanner.apk`. Note: signed with Flutter's debug signing config for testing.
- Git commit/push: Not performed (awaiting user approval per repo workflow).

---

## [93b6e7e] - 2026-12-24 13:00:57 IST

- **Progression**: `b73bf24` --> `adecc9d` --> `93b6e7e`
- **Old Commit Hash**: `b73bf24` (changelog commit: `adecc9d`)
- **New Commit Hash**: `93b6e7e`
- **Timestamp (IST)**: `2026-12-24 13:00:57 IST`
- **Commit Message**: `docs(plan): expand PetFood Scanner implementation plan across all app areas`

### Progression Summary
Expanded IMPLEMENTATION_PLAN.md into a complete PetFood Scanner plan covering UI design, pet profiles, camera scanning, OCR, ingredient analysis, food comparison, history, testing, and APK/AAB generation.
Added Material 3 light/dark layout specs, a multi-pet life-stage suitability matrix, offline rule-based concern analysis, and a three-product comparison matrix.
Documented offline-cached dependency versions, the unit/widget test strategy, Android build risks, and the M1–M6 milestone and screenshot mapping.

### Keylogger Report
No keystrokes were recorded for this session: the newest log `2026-12-24__13-00-46.log` is 0 bytes and `check.ps1` reports `BUILT no` / `RUNNING no` because `klog.exe` is missing.
No keystroke comparison is claimed for commit `93b6e7e`; the plan was written directly in this agent session.
Earlier logs from 2026-12-24 predate this checkpoint and do not cover these edits.

---

## [b73bf24] - 2026-12-24 12:51:44 IST

- **Progression**: `0bc95d4` --> `b73bf24`
- **Old Commit Hash**: `0bc95d4`
- **New Commit Hash**: `b73bf24`
- **Timestamp (IST)**: `2026-12-24 12:51:44 IST`
- **Commit Message**: `docs(template): correct branch, checkpoint, and keylogger instructions in PROMPT.md`

### Progression Summary
Corrected PROMPT.md to push the current `main` branch instead of `master` in Step 3.
Changed Step 1 to "propose a baseline commit" and made its two commits conditional in the commit-count table.
Added a PowerShell `-ExecutionPolicy Bypass` fallback and clarified that `NOT BUILT` means `klog.exe` is missing (not `klog_main.exe`).

### Keylogger Report
No keylogger log was recorded for this session: the newest file `2026-12-24__12-03-10.log` is 0 bytes and `check.ps1` reports `BUILT no`, `RUNNING no`, `LOGGING no`.
The only non-empty log, `2026-12-24__11-03-15.log`, captures earlier prompt drafting rather than these PROMPT.md corrections.
No keystroke comparison is claimed for commit `b73bf24`; the edits were made directly in this agent session.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
