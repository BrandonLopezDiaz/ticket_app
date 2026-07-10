# Ticket App mockups

Static HTML/CSS mockups for reviewing a Bento Grid mobile-first design direction before touching Flutter source.

## Quick review

1. Open `mockups/index.html` in a browser.
2. Review each linked view at a small mobile width first.
3. Use the external theme button above each phone mockup to compare light and dark states.
4. Compare the visual direction against the current Flutter screens before implementation.

## Design system summary

| Token area | Direction |
|---|---|
| Style | Bento Grid UI: modular cards with varied span/emphasis for summary, actions, stats, receipt preview, printer state, and protected settings. |
| Colors | White-fronted parrot palette: light theme uses cream/white base `#FFFAF0`, vivid green `#17633A`, blue wing accent `#2563A8`, orange/red face accents `#C7551F` / `#B4232A`, charcoal text `#17211B`; dark theme keeps the same parrot identity with forest base `#102419` / `#0E2A1B`, emerald surfaces `#163622` / `#1C432B`, cream text/cards `#FFF7E6` / `#F8F0DC`, green primary `#2FA866`, blue wing accent `#6EA8D9`, and restrained orange `#E2833A`. |
| Typography | Inter/system sans for UI; monospace only for receipt previews. |
| Density | Moderate: compact enough for field operators, not cramped. |
| Motion | Low: state feedback should be quick and practical. |

## Bento rules

- Use Bento cards to improve scanning and hierarchy, not as decoration.
- Keep primary tasks visible: create ticket, validate receipt, reprint, save settings.
- Preserve touch targets at 48px or larger and keep Spanish UI copy.
- Do not introduce new product behavior; the print view documents existing printer selection/confirmation and does not add a new PDF action.

## Views included

- `home.html` — ticket list, daily summary, printer state, filters.
- `ticket-form.html` — new ticket form with receipt preview.
- `ticket-detail.html` — receipt detail / reprint view.
- `settings.html` — normal business settings view.
- `settings-unlocked.html` — hidden-phone unlocked state.
- `print-export.html` — printer selection and confirmation states; PDF services are preserved but no new visible PDF action is introduced by this redesign.

## Scope

These files are review artifacts only. They do not modify app code, dependencies, SDD artifacts, or Flutter project configuration.
