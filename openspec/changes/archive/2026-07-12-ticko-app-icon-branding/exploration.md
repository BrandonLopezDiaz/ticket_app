## Exploration: ticko-app-icon-branding

**Raw request**: Replace the installed app icon from Flutter default to the prototype image in `mockups/logo/`, set the Android launcher short name to "Ticko", and capture store listing metadata: store name "Ticko POS: Tickets rápidos" and promotional phrase "Crea e imprime tickets en segundos."

### Current State

The app is an Android-first Flutter project with placeholder branding throughout. The launcher icon is the Flutter default `ic_launcher.png` at 5 Android density buckets. The Android app label is the Dart package name `ticket_app`. iOS, macOS, and Windows platforms exist in the project tree but are not the primary target.

**Current branding artifacts:**

| Layer | Current value | Location |
|-------|--------------|----------|
| Android launcher icon | Flutter default (48–192px, 5 densities) | `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png` |
| Android adaptive icon | NOT configured | No `mipmap-anydpi-v26/ic_launcher.xml` |
| Android app label | `ticket_app` | `AndroidManifest.xml` line 12: `android:label="ticket_app"` |
| iOS display name | `Ticket App` | `ios/Runner/Info.plist`: `CFBundleDisplayName` |
| iOS bundle name | `ticket_app` | `ios/Runner/Info.plist`: `CFBundleName` |
| macOS product name | `$(PRODUCT_NAME)` (Xcode-derived) | `macos/Runner/Info.plist`: `CFBundleName` |
| Windows window title | `L"ticket_app"` | `windows/runner/main.cpp` line 30 |
| Flutter in-app title | `'Ticket App'` | `lib/main.dart` line 26: `MaterialApp(title: …)` |
| pubspec name | `ticket_app` | `pubspec.yaml` line 1 |
| Android applicationId | `com.example.ticket_app` | `android/app/build.gradle.kts` line 24 |
| No `strings.xml` | `android:label` is a raw string, not a string resource reference | — |

**Prototype source image:**

- Path: `mockups/logo/Loro_Ticko.png`
- Format: PNG, 1254 × 1254 px, RGB 8-bit, 1.1 MB
- Suitability: 1254 px is well above the largest required density (xxxhdpi = 192 px). The source is square, matching icon aspect ratio conventions.

### Affected Areas

#### Must change (icon + short name)

- `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png` — Replace 5 density-specific PNGs with resized versions of Loro_Ticko.png
- `android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` — **New file**: adaptive icon definition (Android 8+) pointing to foreground/background drawables
- `android/app/src/main/res/drawable/ic_launcher_background.xml` — **New file**: adaptive icon background layer
- `android/app/src/main/res/drawable/ic_launcher_foreground.xml` or PNG — **New file**: adaptive icon foreground layer
- `android/app/src/main/AndroidManifest.xml` line 12 — Change `android:label` from `"ticket_app"` to `"Ticko"`
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/` — Replace iOS icon set (if iOS is ever built)
- `lib/main.dart` line 26 — Change `MaterialApp.title` from `'Ticket App'` to `'Ticko'`

#### Optional (store metadata — not in the APK)

- Google Play Console: Store listing title = "Ticko POS: Tickets rápidos", short description = "Crea e imprime tickets en segundos."
- Apple App Store Connect: App name = "Ticko POS: Tickets rápidos", subtitle = "Crea e imprime tickets en segundos."

#### Should change (platform consistency)

- `ios/Runner/Info.plist` lines 9–10 — `CFBundleDisplayName` → `"Ticko"`, `CFBundleName` → `"Ticko"`
- `windows/runner/main.cpp` line 30 — Window title string → `L"Ticko"`
- `macos/Runner/Info.plist` — `CFBundleName` → `"Ticko"` *(if `$(PRODUCT_NAME)` is derived from Xcode project name, changes must happen in the `.xcodeproj` bundle)*

#### Do NOT change in this exploration

- `pubspec.yaml` `name: ticket_app` — The Dart package name is a code-level identifier for imports, not a user-facing label. Changing it breaks all internal imports (`package:ticket_app/…`). Leave as-is.
- `applicationId: com.example.ticket_app` — Changing the Android application ID after publishing is a store-breaking change. Defer to a separate store-readiness change.
- `assets/images/turbogas_logo.png` — This is the receipt/in-app logo, not the launcher icon. Separate concern.

### Approaches

#### 1. `flutter_launcher_icons` package (recommended)

Use the established Flutter tooling package `fluttercommunity/flutter_launcher_icons` (pub.dev, High reputation, 84.98 benchmark score). Add as dev_dependency with pubspec config pointing to `Loro_Ticko.png`. Run `dart run flutter_launcher_icons` to auto-generate all density-specific PNGs, adaptive icon XMLs, and iOS icon set. Then manually update labels in manifest and Info.plist.

- **Pros**:
  - Industry-standard Flutter tool, 407 code snippets in docs
  - Generates all 5 Android mipmap densities + iOS AppIcon set + adaptive icons in one command
  - Config lives in `pubspec.yaml` — self-documenting and repeatable
  - Supports Android 13+ monochrome themed icons (`adaptive_icon_monochrome`)
  - Respects `min_sdk_android: 21` (project does not specify a min SDK, but default is 21)
  - Handles `<activity>` vs `<application>` icon reference correctly
- **Cons**:
  - Adds a dev_dependency (~1.5 MB transitively via `image` package)
  - Requires `dart run` before building — part of the setup, not automatic on `flutter build`
  - Adaptive icon background must be set (hex color or separate background image) — needs design decision: what background color?
  - iOS icon generation requires macOS with Xcode installed (not a problem for this project)
- **Effort**: Low — ~5 files to create/edit, plus one dev_dependency entry and pubspec config block

#### 2. Manual PNG resize + direct file replacement

Use ImageMagick (`convert` / `magick`) or the `image` Dart package to manually resize `Loro_Ticko.png` to each density (48, 72, 96, 144, 192 px), replace the 5 `ic_launcher.png` files directly, and optionally create adaptive icon XMLs by hand.

- **Pros**:
  - No additional dependencies
  - Full control over output quality and format
  - Works with any image tooling available on the developer's machine
- **Cons**:
  - No adaptive icon support unless manually created
  - Manual process — easy to miss a density or get sizing wrong
  - Not reproducible without scripting
  - iOS icon set requires manual `Contents.json` updates + dozen sizes
- **Effort**: Medium — manual steps, easy to get wrong, not repeatable

#### 3. Android Studio Image Asset Studio (GUI)

Open the Android project in Android Studio, use Image Asset Studio wizard with `Loro_Ticko.png` as the source, configure foreground/background, and let the IDE generate all resources.

- **Pros**:
  - Zero code changes — purely a resource generation task
  - Handles adaptive icons with preview
  - Standard Android workflow
- **Cons**:
  - Requires Android Studio (CLI-unfriendly)
  - Cannot be automated in CI or repeated without manual steps
  - iOS icons still need separate handling
  - Generated files may not match `flutter_launcher_icons` conventions
- **Effort**: Low-Medium — GUI steps, platform-specific, not scriptable

### Recommendation

**Approach 1: `flutter_launcher_icons`** with adaptive icon support. This is the standard Flutter ecosystem solution. The source image (1254×1254, square, RGB) is ideal for the tool. One `dart run` command generates everything needed for both Android and iOS. The adaptive icon background needs a design decision (see Risks below).

Configuration sketch:

```yaml
# pubspec.yaml additions
dev_dependencies:
  flutter_launcher_icons: ^0.14.4

flutter_launcher_icons:
  image_path: "mockups/logo/Loro_Ticko.png"
  android: true
  adaptive_icon_background: "#FFFFFF"    # ← needs design decision
  adaptive_icon_foreground: "mockups/logo/Loro_Ticko.png"
  min_sdk_android: 21
  ios: true
```

Labels must be updated manually in `AndroidManifest.xml`, `Info.plist`, `main.cpp`, and `main.dart` — `flutter_launcher_icons` does not handle those.

### Design Decisions Needed

1. **Adaptive icon background color or image**: What color/style should sit behind the Loro_Ticko icon foreground on Android 8+? The existing icon has no background layer. Options: solid white `#FFFFFF`, brand color from `AppPalette`, or a separate background image derived from the parrot design.
2. **Monochrome icon (Android 13+ themed icons)**: Should a monochrome version be generated? Requires a separate monochrome image or the foreground used as monochrome source.
3. **iOS vs Android-only scope**: The user said "icono del dispositivo una vez instalado." The project targets Android (`AGENTS.md` confirms Android-first). Should iOS/macOS/Windows icons be generated now or deferred? Recommendation: generate all platforms now while the tooling is set up.
4. **Store listing metadata**: "Ticko POS: Tickets rápidos" and "Crea e imprime tickets en segundos." are store-level entries (Google Play Console / App Store Connect) — not in the APK/IPA. They should be documented for the publishing step but are not code changes.

### Risks

- **Source image size/quality**: `Loro_Ticko.png` is 1.1 MB at 1254×1254. After resize to 192 px (xxxhdpi), output should be ~15–50 KB. The source is adequate quality (RGB, non-interlaced). Risk: Low.
- **Transparency handling**: If the parrot icon has transparency, adaptive icons will show the chosen background color through it. The source image should be checked for alpha channel — `file` output says "RGB" (no alpha), so transparency is not present. Risk: Low — but verify visually.
- **Adaptive icon safe zone**: Android adaptive icons have a 72 px safe zone (inner 66.67% of 108 dp). The parrot design may have elements near edges that get clipped by OEM launcher masks (circle, squircle, rounded square, teardrop). Risk: Medium. Mitigation: Apply a 16% inset (`adaptive_icon_foreground_inset: 16` — the package default) and test on multiple launchers.
- **iOS `remove_alpha_ios`**: Apple requires icons with no transparency. Since the PNG is RGB (no alpha), this is automatically satisfied. Risk: None.
- **`android:label` is a raw string, not a string resource**: Currently `android:label="ticket_app"` in the manifest `<application>` tag. Changing to `"Ticko"` is straightforward. If future localization is needed, extract to `strings.xml`. Risk: Low — no localization needed in current scope.
- **Windows `L"ticket_app"` hardcoded**: Changing the window title is a one-line edit. Risk: Low.
- **macOS `$(PRODUCT_NAME)`**: Derived from Xcode project name `Runner`. Changing this requires updating the `.xcodeproj` bundle or overriding `CFBundleName` directly. Risk: Low — but needs Xcode project file edit or manual plist override.
- **Existing Hive data unaffected**: No persistence changes. Icon and label changes are purely presentation/branding. Risk: None.
- **Store listing is NOT in the APK**: The user's requested store name and promo phrase are Google Play / App Store listing fields. They cannot be configured in code. They must be communicated clearly as store-level actions separate from the code change. Risk: Confusion if the user expects these to appear in the APK.

### Ready for Proposal

**Yes**, with one prerequisite design decision:

> **What adaptive icon background color?** The parrot icon needs a background layer for Android 8+ adaptive icons. Options:
> - `#FFFFFF` (white — neutral, safe for any launcher)
> - Brand color from `AppPalette.greenPrimary` (`#4CAF50`) or `greenDeep`
> - A separate background asset (if the designer provides one)

Recommendation for the proposal: use **white `#FFFFFF`** as default unless the user specifies otherwise. It can always be changed later without affecting anything except the generated resources.

### Appendix: What "Store Name" and "Short Name" actually mean

| User term | Android equivalent | iOS equivalent | Where configured |
|-----------|-------------------|----------------|-----------------|
| "Nombre en la tienda" | Google Play listing title | App Store name | Store console (not in code) |
| "Nombre corto bajo el ícono" | `android:label` in manifest | `CFBundleDisplayName` in Info.plist | Code (this change) |
| "Frase promocional" | Google Play short description | App Store subtitle/promotional text | Store console (not in code) |
