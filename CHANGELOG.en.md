# Changes

[Español](CHANGELOG.md)

## 0.7.0 · 2026-12-11 · build 11 · local delivery

### Added
- Encrypted project treatment declarations and review dates, tracked file inventory and checked deletion, scoped lookup/extracts and data actions, bounded technical history.
- Context reidentification and human review warnings, Spanish/English and native help.
- Encrypted compatibility copy before upgrading a legacy vault; manifest provenance retained after recovery.

### Fixed
- Private file updates use the macOS replacement directory, keep 0600 permissions, reject links/directories and pass the native single-file grant check.
- Explicit parent-folder authorization for legacy compatibility copies. Cancelling or choosing another folder closes the new session and clears prior prepared data; relocating a legacy vault preserves its compatible copy first.
- Restored native content and complete review/save controls at minimum window size, preserving composition A.
- Deleting a vault file keeps its key by default. Revocation is a separate global choice, disabled for earlier-format copies; confirmation explains the effect on every dependent copy.
- Empty cells and revoked references no longer link independent records; unlocking reacquires the necessary parent-folder authorization.
- Authorized restoration remains available with a warning if only history persistence fails, including full or read-only storage; restrictions and external changes still block it.

### Security and distribution
- Restrictions apply to text, tables and Word; fresh authorization for sensitive actions, stale selection checks and rejection of ambiguous shared-reference changes.
- File identity/hash checks before deletion, partial-failure reporting and checked Keychain removal; unlinking inventory metadata does not delete files.
- ZIPFoundation pinned to 0.9.21, configurable signing and bundled project license. Developer ID, notarization and commercialization remain deferred.
- Native acceptance and delivery are recorded in STATUS/VALIDATION. No legal-compliance certification or comprehensive independent security audit.

## 0.6.0 · 2026-12-10 · preview

- Implement the selected A mockup: central document/table, right inspector and persistent review/save strip.
- Red issue states, yellow precautions and green scoped checks, paired with text and symbols.
- Native “?” help for treatments, tokens, _SAFE_ID, inspection, review, vaults, backups and settings.
- Categorized Options, with Spanish/English and Light/Dark/System preserved.
- Inactivity locking (1/5/15/30 minutes), fresh macOS authorization for sensitive actions and one authorization per Word batch.
- Recent-project review reminders and confirmed history forgetting without deleting files, keys or backups.
- 76 Swift tests in 20 suites; existing vault format and cryptography preserved.

## 0.5.0 · 2026-12-10 · preview

- Inspect complete TXT/XLSX output for residual email, formatted RUT and Chilean mobile patterns, with visible coverage limits.
- Record/token/removed-value counts and numbered-column treatments.
- Optional technical JSON after saving/verifying a file or supplying clipboard text, with output hash and no originals or keys.
- Freeze inspected output; changes invalidate review and evidence. No statistical risk score or legal-compliance certification.

## 0.4.1 · 2026-12-06 · preview

### Fixed
- Restore Word folders from any AI with the same vault, without requiring `bael-manifest.json`, RUT, NRC or a teacher generator.
- Restore filename tokens and preserve subfolders with new output files.
- Report documents without tokens separately and block documents containing unknown references.
- ES/EN guidance explains protected Excel → AI → Word → restoration and subsequent PDF generation.
- Preserve strict validation when a manifest is present; synthetic tests cover both routes.

## 0.4.0 · 2026-12-06 · preliminary

- Export header profiles for generating reports from protected Excel without original cell values or keys.
- Adapt the teacher generator: intact tokens, homonyms distinguished by RUT, opaque filenames and integrity/identity manifests.
- Restore Word folders with the same vault, including split-run tokens, tables, headers and footers.
- Create local PDFs after restoration, with inline images and text coverage checks; layout follows the macOS renderer's limits.
- Show completion, unknown-reference and error summaries; retain input and completed results when cancelled.
- Add Spanish/English Reports UI and a complete workflow guide, compatible with existing vaults.

## 0.3.0 · 2026-12-05 · preview

- Create projects with readable vault filenames and a chosen location in a macOS panel.
- Configure the default vault folder in Options and access it directly in panels and Finder.
- Open recents and explicitly look up names of projects from earlier versions.
- Change vault filenames/locations while preserving keys and mappings; no automatic file migration.
- Retain selected-file access with bookmarks and open the chosen file without an extra hidden copy.
- Add family-style GitHub presentation with Spanish/English promotional covers and real synthetic-data screenshots.
- Verify 45 Swift tests, three installer tests and a two-launch sandbox cycle using an external folder.
- Document the future DOCX/PDF batch workflow, not yet implemented.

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
