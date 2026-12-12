# Bael 0.7.0 limits · closure candidate

[Español](LIMITATIONS.md)

- Reversible pseudonymization does not guarantee anonymity. Retained fields and context may identify people. No statistical reidentification assessment or AI classification is provided.
- Protection accepts UTF-8 text and unencrypted XLSX. One selected sheet per export, with unique headers in the first row. Layout, charts, comments and full original workbook structure are not reconstructed.
- Fields you keep are exported as approved. Equivalent mentions elsewhere are not replaced automatically. Names require manual selection.
- Formulas, Excel errors, hidden rows/columns and ambiguous custom date/time formats are rejected. Hidden sheets are omitted with a notice. Date serials preserve the 1900/1904 system and use a basic date style; previews show serials. No recalculation occurs.
- XLSX parsing: 16 MB compressed, 64 MB declared ZIP sizes, 16 MB per part, 1,024 entries, 32 XML levels, 681,000 nodes and 10 seconds per part, 20 visible sheets, 20,000 rows, 129 columns and 220,000 positions per sheet. Present cells across the workbook are also bounded to 220,000. Sparse expansion may be rejected.
- Protection: 128 input columns and 200,000 positions including headers and empty cells. Vault: 100,000 mappings, 100,000 records, up to 32 MB JSON before encryption with a conservative preflight budget that may reject earlier; envelope reads up to 48 MB. Split projects when needed.
- Original text: 2 MB, 500 rules and 20 seconds of protection. Protected output, restorable input and restored output: 4 MB. Exact, case-sensitive UTF-8 matching preserves whole graphemes. No matches is an error. Reserved `[[` and `]]` delimiters are rejected during protection.
- Table restoration needs unique known IDs, the same source export and date system, and unchanged headers. Added analysis columns are supported. A protected column’s token must belong to its row ID.
- Text restoration recognizes exact tokens only. It cannot recover removed references or detect all incorrect semantic attributions of valid tokens. No fuzzy or recursive replacement occurs.
- No automatic entity resolution or homonym merging between files. Record IDs and value tokens are distinct.
- Locking removes visible data and logical session access. Physical memory zeroing, clipboard clearing and deletion of other copies are not guaranteed. Keys use the non-synchronizing macOS login Keychain; no Data Protection Keychain/ThisDeviceOnly claim is made.
- Retention/deletion is manual. Backups and restored files remain sensitive. A backup requires its independent recovery key; Bael cannot recover a lost key.
- Atomic file saves, fingerprints and read metadata checks protect ordinary operations. There is no multi-process transaction or concurrent writer lock. Use one instance per vault.
- Deployment target: macOS 14; executed tests: M1 with 8 GB, macOS 27.3. Other systems/hardware, full keyboard/VoiceOver access and independent comprehensive security audit remain unverified.
- Local ad hoc signed App Sandbox bundle. No Developer ID, notarization or Mac App Store validation. Public source does not imply a notarized public binary.
- Spanish/English UI selection persists. User data, names, tokens and persisted aliases stay unchanged. System menus/panels may follow macOS language.

Position counts are only one budget. Byte size, parser time, nodes, records and mappings can require splitting a file before the position limit is reached.

Locations: changing the default does not move earlier vaults. Explicit lookup inspects up to 50 private-folder files and may request Keychain authorization; recents retain up to 10 entries. Not every file provider, remote volume or sync service has been tested. Names and paths are visible metadata; contents stay encrypted. DOCX batch restoration accepts Word folders without a manifest and checks exact matches with the open vault; it does not validate AI attribution. A present manifest retains its additional checks and is not ignored if invalid. PDFs are generated after restoration using macOS, with layout potentially different from Office. See [batch reports](BATCH_REPORTS.en.md) for limits, unknown references, failures and retention of completed results when cancelled.


Inspection 0.5.0 covers email, formatted RUT and Chilean mobile patterns without existence/check-digit validation; it does not detect all names, sensitive data or indirect identifiers. Text limit 4 MB, inspection limit 15 s. Zero matches does not guarantee anonymity. Technical JSON is unsigned, not tamper-proof or a legal certificate. Clipboard evidence documents supplied UTF-8 bytes, not a file export. See INSPECTION.en.md.

Session security 0.6.0 observes app-local activity timestamps only, never key content or activity in other apps. macOS handles authentication; Bael does not receive the user password. Recent-project review uses up to ten last-opening dates, not data age; forgetting history deletes only recent metadata. Files, keys and backups remain. Locking does not erase exported copies. See [session security](SESSION_SECURITY.en.md).


Management 0.7.0: encrypted payload 2, with a pre-upgrade copy sharing the existing Keychain key. Earlier apps cannot open the new payload. At most 5,000 file references and 8 MB of management JSON within the vault’s 32 MB limit; 128 MB per linked regular file; 1,000 history events, 100 shown; 16,000 bytes per treatment text field and correction. Exact lookup returns at most 200 matches and covers stored mappings/removed fields only. Ambiguous whole-record changes are rejected. Corrections and erasure do not update earlier outputs or external backups. Inventory is not a full-disk search. Local history is neither signed nor tamper-proof. [Guide](PROJECT_MANAGEMENT.en.md).

A portable backup is ready only after you receive and save its key and verify recovery. A late cancellation may leave an encrypted file whose key was not delivered: do not treat it as a confirmed backup; create and verify another before deleting the original. Such cancellation does not change the original.
