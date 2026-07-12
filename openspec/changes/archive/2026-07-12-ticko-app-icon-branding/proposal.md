# Proposal: Ticko App Icon Branding

## Intent

Replace placeholder Flutter launcher branding with the Ticko prototype icon and installed app label. Keep technical package identity stable while documenting store-facing copy for the later release process.

## Scope

### In Scope
- Use `mockups/Logo/Loro_Ticko.png` as the verified launcher icon source.
- Set the installed app label under the device icon to `Ticko`.
- Preserve `pubspec.yaml` package name `ticket_app` and Android `applicationId`.
- Document store metadata: title `Ticko POS: Tickets rápidos`; promo phrase `Crea e imprime tickets en segundos.`
- Use white `#FFFFFF` as the adaptive icon background unless prototype validation shows a safer color.

### Out of Scope
- Publishing to Google Play/App Store or editing store consoles.
- Changing Android `applicationId`, bundle IDs, signing, release channel, or legal store identity.
- Replacing receipt/in-app logo assets such as `assets/images/turbogas_logo.png`.

## Capabilities

### New Capabilities
- `app-branding`: Installed app launcher icon, installed app label, and documented store listing copy.

### Modified Capabilities
- None. Existing `ticket-sharing` behavior is unaffected.

## Approach

Add repeatable launcher icon generation using `flutter_launcher_icons` with `mockups/Logo/Loro_Ticko.png`, Android adaptive icon support, and default background `#FFFFFF`. Update runtime labels manually where required, especially `AndroidManifest.xml` and `MaterialApp.title`. Treat store name and promotional phrase as release/store-console copy, not runtime code.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `pubspec.yaml` | Modified | Add dev tool config only; keep `name: ticket_app`. |
| `android/app/src/main/res/` | Modified/New | Replace launcher icon density assets; add adaptive icon resources. |
| `android/app/src/main/AndroidManifest.xml` | Modified | Set installed label to `Ticko`; keep `applicationId`. |
| `lib/main.dart` | Modified | Align `MaterialApp.title` with `Ticko`. |
| Store/release notes | New | Capture title and promo phrase for publishing workflow. |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| Adaptive icon clipping on OEM masks | Medium | Use default foreground inset and visually verify generated icon. |
| Store copy confused with APK code | Medium | Keep store metadata documented as out-of-code release copy. |
| Accidental package/application ID rename | Low | Explicitly preserve both identifiers in scope and review. |

## Rollback Plan

Revert `pubspec.yaml`, label edits, and generated launcher resources to the previous Flutter defaults. No data migration or persistence rollback is required.

## Dependencies

- `mockups/Logo/Loro_Ticko.png` must remain available as the icon source.
- `flutter_launcher_icons` generation command during implementation.

## Success Criteria

- [ ] Installed Android launcher displays the Ticko icon and label `Ticko`.
- [ ] `pubspec.yaml` package name and Android `applicationId` remain unchanged.
- [ ] Store metadata is documented but not embedded as runtime APK behavior.
- [ ] Expected implementation remains below the 800-line review budget; chained PRs are not forecast.
