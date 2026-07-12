# App Branding Specification

## Purpose

Defines the installed app launcher identity and release/store-console copy for Ticko while preserving technical package identity and leaving receipt branding unchanged.

## Requirements

### Requirement: Installed Launcher Icon

The installed Android app MUST use the Ticko launcher icon derived from `mockups/Logo/Loro_Ticko.png`. Adaptive launcher presentation SHOULD use a white `#FFFFFF` background unless visual validation identifies a safer non-brand-breaking background.

#### Scenario: Launcher displays Ticko icon

- GIVEN the Android app is installed from a build for this change
- WHEN the user views the device launcher
- THEN the launcher icon represents the Ticko artwork from `mockups/Logo/Loro_Ticko.png`
- AND the icon does not show the default Flutter placeholder branding

#### Scenario: Adaptive icon remains visually safe

- GIVEN an Android launcher applies an adaptive icon mask
- WHEN the Ticko launcher icon is rendered
- THEN the foreground remains recognizable and not critically clipped
- AND the background defaults to `#FFFFFF` unless a safer validated background is documented

### Requirement: Installed App Label

The installed app label MUST be `Ticko`. Runtime title metadata used by the app shell SHOULD align with the installed label where the platform exposes it to users.

#### Scenario: Device launcher shows short label

- GIVEN the Android app is installed
- WHEN the user views the app under the device launcher icon
- THEN the visible installed label is `Ticko`

#### Scenario: Store title is not used as launcher label

- GIVEN store metadata includes the title `Ticko POS: Tickets rápidos`
- WHEN the app is installed
- THEN the launcher label remains `Ticko`

### Requirement: Stable Technical Identity

The change MUST preserve the Flutter package name `ticket_app` in `pubspec.yaml` and MUST preserve the Android `applicationId`. It MUST NOT introduce bundle ID, signing, release channel, or legal store identity changes.

#### Scenario: Package metadata remains stable

- GIVEN the branding change is applied
- WHEN project metadata is reviewed
- THEN `pubspec.yaml` still declares package name `ticket_app`
- AND the Android `applicationId` is unchanged

#### Scenario: No release identity changes are included

- GIVEN the branding change is reviewed
- WHEN Android release configuration is inspected
- THEN signing, bundle ID/application ID, and release channel behavior are not changed by this spec

### Requirement: Store Metadata Documentation

Store-facing metadata MUST be documented as release/store-console copy, not embedded as runtime behavior. The documented store title SHALL be `Ticko POS: Tickets rápidos`, and the promotional phrase SHALL be `Crea e imprime tickets en segundos.`

#### Scenario: Store copy is available for release workflow

- GIVEN release documentation for this change is reviewed
- WHEN store metadata is needed
- THEN it provides title `Ticko POS: Tickets rápidos`
- AND promo phrase `Crea e imprime tickets en segundos.`

#### Scenario: Store copy does not alter runtime behavior

- GIVEN the installed app is launched or displayed on-device
- WHEN runtime labels, receipt content, or in-app branding are inspected
- THEN store-console copy is not treated as runtime UI behavior

### Requirement: Receipt Branding Unchanged

The branding change MUST NOT replace receipt or in-app logo assets, including `assets/images/turbogas_logo.png`.

#### Scenario: Receipt logo remains separate

- GIVEN receipt preview, export, or printing behavior is used
- WHEN the receipt logo is loaded
- THEN existing receipt logo behavior remains unchanged
- AND the Ticko launcher icon is not used as a receipt logo replacement
