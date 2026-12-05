# Changes

[Español](CHANGELOG.md)

## 0.2.0 · 2026-12-05 · preview

- Added explicit Applications installation with verification and retention of two local version backups.
- Added Options in the sidebar and macOS Settings, sharing persistent language and appearance preferences.
- Added Spanish and English application controls, help, notices and errors. Data, tokens and persisted identifiers remain stable across languages.
- Increased XLSX input capacity to 200,000 positions, with up to 220,000 output positions for record IDs. Other byte/time/vault limits still apply.
- Split validation errors so duplicate headers, reserved IDs and capacity failures explain their actual cause.
- Verified a synthetic workbook of 5,566 × 21 positions and the maximum short-text input, including exported IDs and restoration.
- Added bilingual public guides, family presentation, AGPL-3.0 license and Ko-fi funding.
- 41 tests in 13 suites pass in Debug and Release. Local package remains ad hoc signed, without notarization.

## 0.1.0 · 2026-12-04 · local preview

Initial native SwiftUI workspace for exact/selective text and XLSX pseudonymization, record IDs, clean sheet export, encrypted vaults, Keychain, independent recovery backups, bounded parsing, local scripts and synthetic examples. Fixed Unicode/grapheme preservation, coordinated cancellation, header collisions and preview layout during implementation.
