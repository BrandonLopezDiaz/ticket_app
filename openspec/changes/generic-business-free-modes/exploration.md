## Exploration: generic-business-free-modes

### Current State

`ticket_app` is an offline Flutter app (Android-first) for thermal ticket CRUD with local Hive storage, receipt PNG sharing, PDF generation, and Bluetooth ESC/POS printing. The architecture follows Clean/Hexagonal layers (domain models → domain repos → data Hive impls → application Riverpod controllers → presentation ConsumerWidget screens → services). However, the app is tightly coupled to a single business identity: **TIRI GAS**, a Mexican gas distributor.

**Hardcoded business identity** spans 6 locations across 3 layers:

| Location | What's hardcoded | Lines |
|---|---|---|
| `lib/services/ticket_formatter.dart` | 6 `static const` fields: business name, RFC, address, phone, leaks phone, permit | 6–12 |
| `lib/domain/models/business_settings.dart` | `defaults()` factory: business name, receipt phones, zip, final message, default tax rate, unit "Lts", product "GAS LP" | 30–44 |
| `lib/services/printer_service.dart` | Logo path `assets/images/turbogas_logo.png` | 101 |
| `lib/services/png_receipt_export_service.dart` | Default `logoAssetPath` to turbogas_logo.png | 25 |
| `lib/presentation/widgets/receipt_preview_card.dart` | Default `logoAssetPath` to turbogas_logo.png | 11 |
| `assets/images/turbogas_logo.png` | The logo image file itself | — |

**Receipt content assumptions** also embed business domain:
- "NOTA DE VENTA" and "CLIENTE" labels
- "Tel:" and "Fugas:" (gas-leak reporting line) line prefixes
- "Gracias por su preferencia" fallback final message
- Fallback customer: "PUBLICO EN GENERAL", generic RFC, "Conocido."
- Default unit: "Lts", default product: "GAS LP", unit label "P-24", account "999"

**Settings configuration** (`BusinessSettings`) is already well-structured with 14 fields covering business name, RFC, address, phones, receipt phones (behind admin gate), zip, final message, tax rate, unit, default product, and theme mode. Settings are persisted under the key `business_settings` in Hive `settings_box`. Each ticket snapshots `BusinessSettings` at creation time, making historical tickets self-contained.

**Admin gate** exists: receipt phone fields are hidden behind a 3-condition gate (dark theme + IVA ≈ 89.01% + 20-second long-press on Save), showing the developer already planned for tiered access.

**Android identity** is placeholder: `applicationId = com.example.ticket_app`, no real signing config, no licensing infrastructure.

**Test coverage** exists in a single 844-line file covering receipt phones, PDF/PNG export, admin gate, HomeScreen layout, share/delete flows. No widget tests for printer service or ticket form save logic.

### Affected Areas

- `lib/services/ticket_formatter.dart` — Central: hardcoded business identity constants (lines 6–12) and receipt line template (lines 27–81). Must become configurable per profile/mode.
- `lib/domain/models/business_settings.dart` — `defaults()` factory (lines 30–44) hardcodes TIRI GAS values. Fields must gain mode awareness (e.g., is enterprise required for certain fields).
- `lib/services/printer_service.dart` — `_loadLogo()` (line 101) hardcodes turbogas_logo. Must accept business profile for logo resolution.
- `lib/services/png_receipt_export_service.dart` — Default `logoAssetPath` (line 25) and constructor. Must accept business profile.
- `lib/services/pdf_export_service.dart` — Uses `TicketFormatter.asReceiptLines()` and Roboto Mono font. Indirectly affected by formatter changes; could benefit from mode-gated PDF export availability.
- `lib/presentation/widgets/receipt_preview_card.dart` — Default `logoAssetPath` (line 11) and fallback business name in logo error builder (line 72). Must use configurable profile.
- `lib/presentation/screens/settings_screen.dart` — Current fields are business-oriented. Must show/hide fields per mode, add mode-specific sections (e.g., license key entry, upgrade prompts).
- `lib/presentation/screens/home_screen.dart` — App bar title "Tickets", summary card, ticket cards. May need mode badges, upgrade CTAs, capability-gated action buttons.
- `lib/presentation/screens/ticket_form_screen.dart` — Creates tickets with `businessSnapshot: settings`. Uses fallbacks like "GAS LP", "Lts", "P-24", "999". Product/unit defaults must come from business profile.
- `lib/presentation/app_palette.dart` — Color palette uses green branding theme. May need to support per-business or per-tier theming.
- `lib/main.dart` — `MaterialApp` title "Ticket App", theme build, supported locales. App title and theme may need to be configurable.
- `lib/application/providers.dart` — Provider graph already well-structured with repository, controller, and service providers. Mode/tier would become a new provider dependency.
- `lib/data/storage/hive_storage.dart` — Two boxes (`tickets_box`, `settings_box`). New mode/tier key would be stored in settings_box.
- `lib/data/repositories/hive_settings_repository.dart` — Reads/writes under `_settingsKey = 'business_settings'`. Must handle mode/tier fields and possibly version migrations.
- `lib/domain/repositories/settings_repository.dart` — Abstract contract. Would gain mode/tier awareness.
- `android/app/build.gradle.kts` — `applicationId = com.example.ticket_app`. May differ per tier if separate APKs are used.
- `android/app/src/main/AndroidManifest.xml` — `android:label="ticket_app"`, Bluetooth permissions. May need per-tier label.
- `assets/images/` — Contains `turbogas_logo.png`. Would need to support configurable or bundled tier-specific logos.
- `test/configurable_secret_business_phones_test.dart` — 844-line test file. Must be updated for profile changes and mode-gated behavior.

### Approaches

#### 1. Incremental refactor inside current app (recommended)

Evolve the existing codebase without rewriting. Extract business identity into a configurable `BusinessProfile` object, introduce an `AppMode` enum, add capability gates throughout, and migrate the existing TIRI GAS identity into a default profile that existing data inherits.

- **Pros**:
  - Preserves existing architecture, tests, and user data
  - Incrementally deliverable — each capability gate can be its own PR
  - Existing users keep their data; upgrade path is just an app update
  - Hive's schema-less `Box<Map>` makes backward-compatible field additions easy
- **Cons**:
  - 6+ hardcoded locations may have subtle coupling that emerges during refactor
  - Green brand palette is baked into theme — may need abstracting
  - "Fugas" label is gas-domain-specific but deeply embedded in receipt format
  - Android `applicationId` change requires store coordination if rebranding
- **Effort**: Medium — ~25–35 files touched, but changes are surgical (extract, parameterize, gate)

#### 2. Modularize with capability/tier configuration

Go further than approach #1: introduce a formal module/package boundary for the "business engine" (models, formatting, export, printing) vs. the "tier shell" (mode selection, licensing, upgrade UI). Use dependency injection to swap implementations per mode.

- **Pros**:
  - Cleaner separation — mode-specific code lives in dedicated packages
  - Easier to add future tiers without touching core
  - Enables A/B testing of free vs business UX
- **Cons**:
  - Over-engineering for a single-platform offline app
  - Flutter monorepo/multi-package setup adds build complexity
  - Dart package boundaries may not be worth it for an app with ~15 source files
- **Effort**: High — package extraction, build config changes, inter-package contracts

#### 3. New project / rewrite

Start fresh with a new Flutter project, copying relevant logic and redesigning around multi-tenant/multi-mode from day one.

- **Pros**:
  - Clean slate — no technical debt from single-company assumptions
  - Can pick new architecture patterns, better state management, newer Flutter APIs
  - Can design multi-tenancy from scratch if needed
- **Cons**:
  - Loses all existing users, data, and testing investment
  - Massive effort — essentially rebuilding the entire app
  - No clear justification: current architecture is solid, just needs parameterization
  - Rewrites introduce new bugs on paths that already work
- **Effort**: Very High — full rebuild

### Recommendation

**Approach 1: Incremental refactor**. The current architecture is well-structured (Clean/Hexagonal layers, abstract repos, Riverpod DI, snapshot-based ticket storage). The problems are all about hardcoded constants and assumptions, not fundamental architectural flaws. The refactor can be delivered in sequenced PRs:

1. **Phase 1: Extract BusinessProfile** — Move hardcoded constants into a serializable `BusinessProfile` that lives alongside `BusinessSettings` in the domain layer. `TicketFormatter` accepts a profile parameter. Existing TIRI GAS values become the default profile.
2. **Phase 2: Introduce AppMode** — `AppMode.free | business | enterprise` enum stored in Hive. Add mode provider to the Riverpod graph.
3. **Phase 3: Capability gates** — Add mode checks to printing, PDF export, ticket count limits, watermarking, admin settings.
4. **Phase 4: UI adaptation** — Mode-aware app bar, settings sections, upgrade prompts, capability-disabled button states.
5. **Phase 5: Branding/theming** — Logo resolution from profile, configurable color palette (optional, could be enterprise-only).

Each phase delivers independent value and can be verified/tested incrementally.

### Risks

- **Data migration**: Existing tickets have `businessSnapshot` embedded. Old tickets would show the old TIRI GAS identity unless the snapshot is upgraded. Mitigation: old snapshots stay as-is (they're historical records). New tickets capture the current profile.
- **Receipt format compatibility**: Changing "Fugas:" to something generic like "Emergencias:" could confuse existing users. Mitigation: make receipt field labels configurable per profile with sensible defaults.
- **Android identity change**: If the app is already published on Play Store, changing `applicationId` or `android:label` requires coordination. Mitigation: don't change for existing business tier; new tiers could be separate apps or flavors if needed.
- **Admin gate coupling**: The secret gate logic (dark theme + IVA ≈ 89.01% + 20s press) should remain for enterprise mode but must not gate free-mode features that shouldn't be hidden. Mitigation: gate moves with mode — free mode never shows the gate, business/enterprise can.
- **Testing coverage gap**: Only one test file exists. Refactoring the formatter will require expanding tests. Mitigation: add tests for BusinessProfile serialization, mode gating, and cap-disabled states in Phase 1.
- **Backward-compatible storage**: Adding `appMode` to the settings box must not break existing installs. Mitigation: `fromMap` defaults to `business` mode when the key is absent, preserving existing behavior.

### Ready for Proposal

**Yes**, with the following prerequisite decisions needed from the product owner:

1. **Feature matrix**: What exactly are the capabilities of free vs business vs enterprise? (ticket limits? printing? PDF? admin gate? branding? reports?)
2. **Monetization model**: How is business/enterprise unlocked? (license key? in-app purchase? separate APK? activation code?)
3. **Single APK vs flavors**: One APK with internal mode switch, or separate APK per tier? (affects Android build config and store listings)
4. **Data privacy**: For free users, what happens to data if they don't upgrade? Is there an export path?
5. **Multi-business support**: Does a single installation serve one business or multiple? (affects whether BusinessProfile is singular or a list)
6. **White-label depth**: Is full theming (colors, fonts, receipt structure) needed, or just logo + business info?
7. **Existing user migration**: Are current TIRI GAS users auto-upgraded to business/enterprise, or do they need to re-authenticate?
8. **Future features**: Are cloud backup, multi-device sync, reports, or analytics on the roadmap? (They'd need infrastructure the app currently lacks.)
