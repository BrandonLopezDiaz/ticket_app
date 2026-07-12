# Agent Notes — ticket_app

## Project shape
- Offline Flutter app for Android-first thermal ticket CRUD, local Hive storage, receipt PNG sharing, PDF generation service, and Bluetooth ESC/POS printing. No backend or sync.
- Dart SDK constraint is `^3.11.0`; dependencies are pinned in `pubspec.lock`.
- This is a Git repo. No CI workflows or repo-local OpenCode/Cursor/Claude/opencode config files were found.
- `openspec/` contains SDD artifacts, including an active `generic-business-free-modes` exploration; do not treat it as runtime app code.
- `README.md` is partly stale: Home no longer exposes “Exportar todo a PDF”, and logos are not omitted.

## Commands
```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter test test/configurable_secret_business_phones_test.dart  # focused existing suite
flutter run        # requires Android device/emulator; printing requires a paired 57/58mm ESC/POS printer
```

## Architecture boundaries
| Layer | Path | Keep in mind |
|---|---|---|
| Domain models | `lib/domain/models/` | Manual `toMap()` / `fromMap()` serialization for Hive |
| Domain repos | `lib/domain/repositories/` | Abstract contracts: `TicketRepository`, `SettingsRepository` |
| Data | `lib/data/` | Hive implementations over `Box<Map>`; no adapters/codegen |
| Application | `lib/application/` | Riverpod providers/controllers; controllers load state in constructors |
| Presentation | `lib/presentation/` | `ConsumerWidget` / `ConsumerStatefulWidget` screens and widgets |
| Services | `lib/services/` | Receipt formatting, PDF/PNG export, Bluetooth printing |

## App wiring/UI
- `TicketApp` in `lib/main.dart` builds Material 3 light/dark themes from `AppPalette`, reads `BusinessSettings.themeMode`, and supports `es-MX`, `es`, and `en` locales.
- `ReceiptPreviewCard` is shared by Home and ticket form flows and loads the same `assets/images/turbogas_logo.png` logo as exports/printing.

## Persistence
- `main()` calls `WidgetsFlutterBinding.ensureInitialized()` then `HiveStorage.init()` before `runApp()`.
- Hive boxes: `tickets_box` and `settings_box`, both opened as `Box<Map>`.
- Settings live under key `business_settings` in `settings_box`.
- Repositories cast stored maps with `entry.cast<dynamic, dynamic>()`; do not add Hive adapters unless you migrate existing data intentionally.

## Receipt/business data gotchas
- `TicketFormatter.fixedBusinessName`, `fixedBusinessRfc`, `fixedBusinessAddress`, and `fixedPermit` are hardcoded receipt header values.
- `BusinessSettings` is snapshotted into each ticket and affects defaults/final message; `receiptPhone` and `receiptLeaksPhone` override header phone lines when present, falling back to `TicketFormatter.fixedPhone` / `fixedLeaksPhone`.
- Receipt phone controls in Settings are intentionally hidden behind an admin gate: dark theme, IVA near `0.8901`, then a 20-second long press on Save.
- `TicketFormatter.asReceiptLines(..., width: 42)` is the shared source for PDF and PNG exports; printer output uses the default width `32`.

## Exporting and printing
- Current per-ticket sharing in `HomeScreen` uses `PngReceiptExportService.exportAndShare()` and `share_plus`, writing `exports/ticket_<folio>.png` at 576px width.
- `PdfExportService` and `pdfExportServiceProvider` still exist and write `exports/*.pdf` with Roboto Mono on A4, but `HomeScreen` currently shares PNG tickets instead of calling PDF export.
- `PrinterService` prints to 58mm ESC/POS using `esc_pos_utils_plus`, `PaperSize.mm58`, Latin-1 codec, and CP1252 code table.
- `TicketFormatter` and `PrinterService` each have their own `_sanitizeText`; update both when changing receipt character handling. The printer version also normalizes smart quotes.
- Both PNG export and printer logo loading expect `assets/images/turbogas_logo.png` from the `assets/images/` asset directory. Missing/invalid logos are silently ignored.
- Keep `PrinterService._readValue()` support for the misspelled `macAdress` key from `print_bluetooth_thermal`.

## Android/build facts
- Bluetooth manifest permissions: Android 12+ `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN` (`neverForLocation`); Android <=11 `BLUETOOTH`, `BLUETOOTH_ADMIN`, `ACCESS_FINE_LOCATION` with `maxSdkVersion="30"`.
- Runtime permissions are requested in `PrinterService.requestPermissions()` for `bluetoothScan`, `bluetoothConnect`, and `locationWhenInUse`.
- `android/app/build.gradle.kts` still uses `namespace` / `applicationId` = `com.example.ticket_app`.
- Release builds use debug signing config; generated APKs are not store-ready.
- `android/local.properties` provides `flutter.sdk`; do not commit machine-specific local paths.

## Testing notes
- `analysis_options.yaml` only includes `package:flutter_lints/flutter.yaml`.
- Existing tests are in `test/configurable_secret_business_phones_test.dart`; they cover receipt phones, PDF/PNG export services, and Settings secret controls.
- `/build/` is generated output; never use it as source evidence.
