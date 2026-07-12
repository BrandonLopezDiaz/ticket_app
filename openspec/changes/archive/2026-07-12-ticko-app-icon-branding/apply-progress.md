# Apply Progress: Ticko App Icon Branding

## Status

Complete — all implementation and verification tasks in `tasks.md` are marked `[x]`.

## Mode

Standard mode. Strict TDD mode is disabled for this project/change.

## Completed Tasks

- [x] 1.1 Added `flutter_launcher_icons: ^0.14.4` and config using `mockups/Logo/Loro_Ticko.png`, Android output name `launcher_icon`, iOS enabled, white adaptive background, same adaptive foreground, and Android min SDK 21.
- [x] 1.2 Ran `flutter pub get` and updated `pubspec.lock`.
- [x] 2.1 Ran `dart run flutter_launcher_icons` and generated Android/iOS launcher assets.
- [x] 2.2 Set Android installed label to `Ticko` and pointed Android launcher icon to generated `@mipmap/launcher_icon` so the configured asset is actually used.
- [x] 2.3 Set iOS `CFBundleDisplayName` to `Ticko` while preserving `CFBundleName` and bundle identifier settings.
- [x] 2.4 Set `MaterialApp.title` to `Ticko`.
- [x] 3.1 Verified generated Android launcher assets and iOS AppIcon assets exist.
- [x] 3.2 Ran formatter.
- [x] 3.3 Ran analyzer.
- [x] 3.4 Ran tests.
- [x] 3.5 Verified `pubspec.yaml` name remains `ticket_app` and Android `applicationId` remains `com.example.ticket_app`.
- [x] 3.6 Verified `assets/images/turbogas_logo.png` has no diff.

## Work Unit Evidence

| Evidence | Result |
|---|---|
| Focused test command and exact result | `flutter test` → exit 0, 24 tests passed. |
| Runtime harness command/scenario and exact result | `flutter build apk --debug` → first run timed out at 300s with exit 143; retry completed successfully and built `build/app/outputs/flutter-apk/app-debug.apk` in 125.5s. |
| Rollback boundary | Revert `pubspec.yaml`, `pubspec.lock`, generated Android launcher resources under `android/app/src/main/res/`, iOS AppIcon assets under `ios/Runner/Assets.xcassets/AppIcon.appiconset/`, label/title edits in `AndroidManifest.xml`, `Info.plist`, `lib/main.dart`, and SDD release/apply artifacts. No Hive data, receipt logo, PDF/PNG export, or printing behavior rollback is needed. |

## Commands Run

| Command | Outcome |
|---|---|
| `flutter pub get` | Success. Dependencies resolved; `flutter_launcher_icons` locked. Flutter reported newer package versions are available but incompatible with current constraints. |
| `dart run flutter_launcher_icons` | Success. Generated Android default/adaptive icons, created `colors.xml`, generated `mipmap-anydpi-v26/launcher_icon.xml`, and overwrote iOS launcher icons. Tool printed `No platform provided` but exited successfully. |
| `dart format lib test` | Success. Formatted 22 files; 4 files changed. Besides `lib/main.dart`, existing unrelated formatting changes were applied to `lib/application/business_settings_controller.dart`, `lib/domain/models/ticket.dart`, and `lib/services/printer_service.dart`. |
| `flutter analyze` | Success. No issues found. |
| `flutter test` | Success. 24 tests passed. PDF font fallback warnings appeared in the existing test path, but tests passed. |
| `flutter build apk --debug` | First run timed out after 300s with exit 143; retry succeeded and produced the debug APK. |

## Files Changed by This Apply Scope

| File / Path | Action | Notes |
|---|---|---|
| `pubspec.yaml` | Modified | Added `flutter_launcher_icons` dev dependency and config; preserved `name: ticket_app`. |
| `pubspec.lock` | Modified | Locked launcher icon generator dependencies after `flutter pub get`. |
| `android/app/src/main/AndroidManifest.xml` | Modified | Set installed label to `Ticko`; icon now references generated `@mipmap/launcher_icon`. |
| `android/app/src/main/res/mipmap-*/launcher_icon.png` | Added | Generated Android launcher density icons. |
| `android/app/src/main/res/mipmap-anydpi-v26/launcher_icon.xml` | Added | Generated adaptive icon XML using white background color and foreground inset. |
| `android/app/src/main/res/drawable-*/ic_launcher_foreground.png` | Added | Generated adaptive foreground density assets. |
| `android/app/src/main/res/values/colors.xml` | Added | Defines `ic_launcher_background` as `#FFFFFF`. |
| `ios/Runner/Assets.xcassets/AppIcon.appiconset/` | Modified/Added | Generated Ticko iOS AppIcon PNGs and updated `Contents.json`. |
| `ios/Runner/Info.plist` | Modified | Set `CFBundleDisplayName` to `Ticko`; preserved `CFBundleName` as `ticket_app`. |
| `lib/main.dart` | Modified | Set `MaterialApp.title` to `Ticko`. |
| `openspec/changes/ticko-app-icon-branding/tasks.md` | Modified | Marked implementation and verification tasks complete. |
| `openspec/changes/ticko-app-icon-branding/release-metadata.md` | Added | Documents store title and promotional phrase as release/store-console copy only. |
| `openspec/changes/ticko-app-icon-branding/apply-progress.md` | Added | This progress report. |

## Existing Worktree Notes

The worktree already contained unrelated modifications before this apply phase, including `AGENTS.md`, provider/home/PDF/test/generated plugin files, `lib/services/png_receipt_export_service.dart`, `mockups/Logo/`, `openspec/`, and `definición/`. Those were not reverted. The required formatter also changed three previously unmodified Dart files outside the branding scope; they are called out above.

## Deviations / Notes

- The task text mentioned `ic_launcher` adaptive XML names, but the required config uses `android: "launcher_icon"`; `flutter_launcher_icons` therefore generated `launcher_icon.xml` and `launcher_icon.png` resources. The Android manifest was updated to `@mipmap/launcher_icon` so the installed app uses the generated Ticko icon.
- The iOS generator produced 21 PNG files in the AppIcon set, not only 16. This is tool output from `flutter_launcher_icons` v0.14.4.
- `assets/images/turbogas_logo.png` has no git diff and receipt/export/printing code paths were not changed for launcher branding.

## Remaining Tasks

None for apply. Recommended next phase: `sdd-verify`.
