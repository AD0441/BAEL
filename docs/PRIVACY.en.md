# Privacy

[Español](PRIVACY.md)

Bael processes text, XLSX and report batches locally. The product has no accounts, telemetry, AI calls or network entitlement. External analysis is performed separately by the user. Development dependency resolution and voluntarily opening Ko-fi use external services.

Original identifiers and removed fields are stored in a local AES-256-GCM encrypted vault. The random 256-bit key is kept in the non-synchronizing login Keychain. The internal project name is encrypted; envelope metadata includes format/version and vault UUID. Vault filenames are readable and visible in Finder. Recent-project names, paths and dates are local metadata stored with access bookmarks, without keys or document contents. A backup has an independent random recovery key, displayed for the user to store separately. Bael cannot recover it if lost.

Files are opened through native selectors; originals are read only and exports use separate destinations. Clipboard access occurs when the user presses Paste or Copy. Locking removes sensitive state from the visible workspace and logical service session; it does not guarantee physical memory zeroing or removal of clipboard/history/other copies.

Protected output still includes retained fields, context and linkable tokens. Pseudonymization is reversible and does not guarantee anonymity. Restored output is sensitive. Review data and issues before sharing.

The language preference translates Bael controls and messages; user text, cells, project names, tokens and persisted identifiers are not translated. Public fixtures and screenshots contain fictional data. Never attach real documents, vaults, backups or keys to issues.

See [security](../SECURITY.en.md) and [limits](LIMITATIONS.en.md) for implementation boundaries. A local signed build and passing tests do not constitute an independent comprehensive security audit.

Users choose each vault’s filename and location. Options remembers a default folder using macOS security-scoped bookmarks. Sessions retain selected-file access until lock/close. Opening a vault does not make a hidden extra copy. Earlier-project discovery reads names with Keychain only on explicit action, falling back to filenames when unavailable. Changing the default folder does not move files. Moving a vault is explicit and verifies the new destination before removing the source.


## Report batches

The shareable profile contains original header labels, aliases, treatments and a vault ID, without original cell values or keys. The manifest contains tokens, opaque filenames and Word hashes. Report folders are selected for the operation and are not added to recent projects. Restored Word/PDF documents, filenames and the JSON summary contain sensitive data and are not automatically encrypted. Bael creates a new private folder without overwriting input Word files. Cancellation retains completed documents and their summary. PDF rendering uses macOS locally, without Office, LibreOffice or a remote service. The teacher-report generator is a separate tool.


For Word folders without a manifest, Bael computes an in-memory list of relative paths and hashes to detect changes before restoration. The AI does not need the vault or its keys; sharing the protected Excel file is your own action. Output and its summary contain restored data and stay in the destination you choose.


Inspection 0.5.0 counts patterns locally across the complete output. Optional technical JSON is saved to a chosen destination with date/version/counts/numbered treatments and output hash. It contains no cells, originals, file/project/column names, paths, tokens, vault ID or keys. Counts and hashes remain metadata, not certified anonymous information. In 0.7.0 a separate bounded encrypted operation history is retained inside the vault. In-memory evidence is cleared when the result is invalidated or locked.

Session security 0.6.0 observes app-local activity timestamps only, never key content or activity in other apps. macOS handles authentication; Bael does not receive the user password. Recent-project review uses up to ten last-opening dates, not data age; forgetting history deletes only recent metadata. Files, keys and backups remain. Locking does not erase exported copies. See [session security](SESSION_SECURITY.en.md).


0.7.0 encrypts treatment declarations, file references and bounded technical history inside the vault. Subject-data extracts and exported histories contain sensitive information outside vault encryption. Legacy compatibility copies share the original Keychain key and are distinct from portable backups. Removing inventory references does not delete files. [Management and limits](PROJECT_MANAGEMENT.en.md).
