# Tasks: Ticko App Icon Branding

## Review Workload Forecast

| Field | Value |
|-------|-------|
| Estimated changed lines | ~100–150 |
| 400-line budget risk | Low |
| 800-line budget risk | Low |
| Chained PRs recommended | No |
| Delivery strategy | auto-forecast |
| Chain strategy | size-exception |

Decision needed before apply: No
Chained PRs recommended: No
Chain strategy: size-exception
400-line budget risk: Low

### Suggested Work Units

| Unit | Goal | Likely PR | Notes |
|------|------|-----------|-------|
| 1 | Add `flutter_launcher_icons`, generate icons, update labels, verify | PR 1 | Single PR; ~100–150 lines, independent scope |

## Phase 1: Dependency & Configuration

- [x] 1.1 Add `flutter_launcher_icons: ^0.14.4` to `dev_dependencies` in `pubspec.yaml` and append config block: `image_path: mockups/Logo/Loro_Ticko.png`, `android: "launcher_icon"`, `ios: true`, `adaptive_icon_background: "#FFFFFF"`, `min_sdk_android: 21`
- [x] 1.2 Run `flutter pub get` to lock dependency and update `pubspec.lock`

## Phase 2: Icon Generation & Label Updates

- [x] 2.1 Run `dart run flutter_launcher_icons` to generate Android mipmap density icons, adaptive icon XMLs (`mipmap-anydpi-v26/ic_launcher.xml`, `drawable/ic_launcher_background.xml`, `drawable/ic_launcher_foreground.xml`), and iOS AppIcon set
- [x] 2.2 Change `android:label` from `ticket_app` to `Ticko` in `android/app/src/main/AndroidManifest.xml`
- [x] 2.3 Change `CFBundleDisplayName` from `Ticket App` to `Ticko` in `ios/Runner/Info.plist`; preserve `CFBundleName` and bundle identifier
- [x] 2.4 Change `MaterialApp(title:)` from `'Ticket App'` to `'Ticko'` in `lib/main.dart`

## Phase 3: Verification

- [x] 3.1 Verify generated assets exist: 5 Android mipmap `ic_launcher.png`, 3 adaptive icon XMLs, 16 iOS AppIcon PNGs
- [x] 3.2 Run `dart format lib test` to confirm formatting
- [x] 3.3 Run `flutter analyze` to confirm zero warnings
- [x] 3.4 Run `flutter test` to confirm existing suite passes
- [x] 3.5 Verify `pubspec.yaml` `name: ticket_app` and `android/app/build.gradle.kts` `applicationId` are unchanged
- [x] 3.6 Verify `assets/images/turbogas_logo.png` is untouched — receipt branding preserved
