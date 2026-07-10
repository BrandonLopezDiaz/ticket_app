# Agent Notes — ticket_app

## What this is
Offline Android Flutter app (Dart SDK `^3.11.0`) for thermal-ticket CRUD, PDF export, and Bluetooth ESC/POS printing. Single-device, no sync, no backend.

## Commands
```bash
flutter pub get          # first run — install dependencies
flutter analyze          # lint check (flutter_lints v6, default rule set)
flutter test             # no tests exist yet
flutter run              # needs Android device/emulator + paired 58mm ESC/POS printer
```

## Architecture boundaries that matter

| Layer | Dir | Contract |
|-------|-----|----------|
| Domain models | `lib/domain/models/` | `toMap()` / `fromMap()` for Hive serialization |
| Domain repos | `lib/domain/repositories/` | Abstract classes — `SettingsRepository`, `TicketRepository` |
| Data (Hive) | `lib/data/` | `Box<Map>` — no type adapters, no codegen |
| Application | `lib/application/` | Riverpod `StateNotifier<AsyncValue<T>>`; controllers auto-load in constructor |
| Presentation | `lib/presentation/screens/` | `ConsumerWidget` / `ConsumerStatefulWidget` |
| Services | `lib/services/` | Formatting, PDF export, Bluetooth printing |

**Critical: Business info lives in TWO independent places.**
- `TicketFormatter` has six `static const` fields (`fixedBusinessName="TIRI GAS"`, `fixedBusinessRfc`, `fixedBusinessAddress`, `fixedPhone`, `fixedLeaksPhone`, `fixedPermit`) — these form the receipt header for EVERY ticket.
- `BusinessSettings` (persisted in `settings_box`) only feeds the `finalMessage` at the bottom of receipts.
- Changing business info in the Settings screen will NOT update receipt headers. Change `TicketFormatter.fixed*` constants to update headers.

## Persistence

- Hive boxes: `tickets_box` and `settings_box`, both `Box<Map>`.
- No type adapters registered — no `.g.dart` files, no `HiveType` annotations.
- Manual serialization: `toMap()` returns `Map<String, dynamic>`, repo casts to `Map<dynamic, dynamic>` on read.
- `HiveStorage.init()` opens both boxes after `ensureInitialized()` in `main()`.
- Settings are stored under a single key `business_settings` inside `settings_box`.

## Formatting, PDF, and printing gotchas

- Two `_sanitizeText` implementations exist: one in `TicketFormatter`, one in `PrinterService`. If you fix one, check the other. The printer version also handles smart quotes; the formatter version does not.
- Printer output: 58mm paper, CP1252 code table, Latin-1 codec (`esc_pos_utils_plus`). Non-ASCII characters become spaces.
- PDF export: `TicketFormatter.asReceiptLines(..., width: 42)`, writes to app documents `exports/` directory, uses Roboto Mono font, A4 pages.
- Logo: `PrinterService._loadLogo()` expects `assets/images/turbogas_logo.png`, resizes to ≤384px width rounded to 8px. Missing/invalid logo is silently ignored.
- `PrinterService._readValue` handles the misspelled key `macAdress` (single `d`) from `print_bluetooth_thermal`; do not remove it.

## Bluetooth permissions

AndroidManifest.xml declares:
- Android 12+: `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN`
- Android ≤11: `BLUETOOTH`, `BLUETOOTH_ADMIN`, `ACCESS_FINE_LOCATION` capped at `maxSdkVersion="30"`

Runtime: `PrinterService.requestPermissions()` asks for `bluetoothScan`, `bluetoothConnect`, and `locationWhenInUse` via `permission_handler`.

## Build and release gotchas

- Release builds use the debug signing config in `android/app/build.gradle.kts`; generated APKs are not store-ready.
- `applicationId` and `namespace` are `com.example.ticket_app`; change both for a real release.
- `/build/` contains compiled assets — never use it as source evidence.
- `local.properties` must contain `flutter.sdk` for Gradle builds.

## Environment

- No Git repository — no `.git/` directory. Avoid git commands unless `.git/` appears later.
- No CI — no `.github/workflows/` or equivalent found.
- No tests — zero `test/` Dart files exist.
- Flutter may not be available in this execution environment. Verify with `which flutter` before running Flutter commands; if unavailable, defer to the local toolchain.
