# Design: Ticko App Icon Branding

## Technical Approach

Add repeatable launcher icon generation with `flutter_launcher_icons`, using the verified existing icon source `mockups/Logo/Loro_Ticko.png` exactly as-is. Keep the current `mockups/Logo/` directory casing. Generate Android and iOS launcher assets, use Android adaptive background `#FFFFFF`, set installed labels to `Ticko`, and align `MaterialApp.title`. Preserve technical identity: `pubspec.yaml` `name: ticket_app`, Android namespace/applicationId `com.example.ticket_app`, iOS bundle identifier settings, signing, and release channels stay unchanged. Receipt branding remains separate and continues to use `assets/images/turbogas_logo.png`.

## Architecture Decisions

| Decision | Choice | Alternatives considered | Rationale |
|---|---|---|---|
| Icon source | Use `mockups/Logo/Loro_Ticko.png`. | Normalize the directory casing before generation. | The verified repository path has capital `Logo`; using it directly avoids case-sensitive build failures and unnecessary directory churn. |
| Icon generation | Add `flutter_launcher_icons` as a dev dependency and configure it in `pubspec.yaml`. | Manually resize each platform asset. | Generated assets are repeatable and reduce density/adaptive icon mistakes. |
| Adaptive icon | Use `adaptive_icon_background: "#FFFFFF"` and the same foreground image. | Derive a color from the logo/app palette. | White is explicitly requested and avoids broader brand-token changes. |
| Labels and identity | Set Android `android:label`, iOS `CFBundleDisplayName`, and `MaterialApp.title` to `Ticko`; do not change package IDs. | Use store title as runtime label or rename app IDs. | The user-facing short label changes while technical package/application identity remains stable. |
| Receipt boundary | Do not change receipt preview/export/printing logo paths. | Reuse launcher icon in receipts. | Receipt flows intentionally use `assets/images/turbogas_logo.png`; launcher branding is unrelated. |

## Data Flow

```text
mockups/Logo/Loro_Ticko.png
  └─ pubspec.yaml flutter_launcher_icons config
       ├─ android/app/src/main/res/mipmap-*/ic_launcher.png
       ├─ android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
       ├─ android/app/src/main/res/drawable*/ adaptive resources
       └─ ios/Runner/Assets.xcassets/AppIcon.appiconset/*

AndroidManifest.xml android:label ──→ Android launcher label: Ticko
Info.plist CFBundleDisplayName ────→ iOS display name: Ticko
MaterialApp.title ─────────────────→ Flutter app metadata: Ticko
```

## File Changes

| File | Action | Description |
|---|---:|---|
| `pubspec.yaml` | Modify | Add `flutter_launcher_icons` dev dependency and config: Android/iOS enabled, `image_path: mockups/Logo/Loro_Ticko.png`, adaptive background `#FFFFFF`, adaptive foreground from the same image. Keep `name: ticket_app`. |
| `pubspec.lock` | Modify | Lock the dev dependency after `flutter pub get`. |
| `android/app/src/main/res/` | Modify/Create | Generated launcher density and adaptive icon resources. |
| `ios/Runner/Assets.xcassets/AppIcon.appiconset/` | Modify | Generated iOS app icon set. |
| `android/app/src/main/AndroidManifest.xml` | Modify | Change `android:label` from `ticket_app` to `Ticko`; keep `android:icon="@mipmap/ic_launcher"`. |
| `ios/Runner/Info.plist` | Modify | Change `CFBundleDisplayName` from `Ticket App` to `Ticko`; keep `CFBundleName` and bundle identifier settings unchanged. |
| `lib/main.dart` | Modify | Change `MaterialApp(title:)` from `Ticket App` to `Ticko`. |
| `assets/images/turbogas_logo.png` | Unchanged | Receipt preview, PNG/PDF export, and printer logo behavior remain untouched. |

## Interfaces / Contracts

No runtime APIs, repositories, domain models, Hive schemas, receipt formatting contracts, or printer contracts change. The only new contract is build-time: launcher assets are generated from `mockups/Logo/Loro_Ticko.png` using `flutter_launcher_icons`.

## Testing Strategy

| Layer | What to Test | Approach |
|---|---|---|
| Static config | Exact icon path, white adaptive background, `Ticko` labels, stable IDs. | Review `pubspec.yaml`, `AndroidManifest.xml`, `Info.plist`, `lib/main.dart`, and `android/app/build.gradle.kts`. |
| Generation | Android adaptive/density icons and iOS AppIcon assets are produced. | Run `flutter pub get`, then `dart run flutter_launcher_icons`. |
| App health | Branding config does not break app code. | Run `dart format lib test`, `flutter analyze`, and `flutter test`. |
| Manual verification | Installed Android launcher shows Ticko icon and label. | Build/install on Android emulator/device and inspect launcher icon/label. |

## Threat Matrix

N/A — no routing, shell, subprocess, VCS/PR automation, executable-file classification, or process-integration boundary is introduced by this design.

## Migration / Rollout

No data migration required. Roll out through the normal app build with generated assets checked in. Store title `Ticko POS: Tickets rápidos` and promo phrase `Crea e imprime tickets en segundos.` remain release/store-console documentation, not runtime app behavior.

## Rollback Notes

Revert `pubspec.yaml`, `pubspec.lock`, generated Android/iOS icon assets, `AndroidManifest.xml`, `Info.plist`, and `lib/main.dart`. No Hive data, settings, receipt export, printer, or business-logo rollback is required.

## Open Questions

None.
