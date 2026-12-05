# Privacy

[Español](PRIVACY.md)

Bael processes text and XLSX locally. The product has no accounts, telemetry, AI calls or network entitlement. External analysis is performed separately by the user. Development dependency resolution and voluntarily opening Ko-fi use external services.

Original identifiers and removed fields are stored in a local AES-256-GCM encrypted vault. The random 256-bit key is kept in the non-synchronizing login Keychain. Project names are inside encrypted content; envelope metadata includes format/version and vault UUID. A backup has an independent random recovery key, displayed for the user to store separately. Bael cannot recover it if lost.

Files are opened through native selectors; originals are read only and exports use separate destinations. Clipboard access occurs when the user presses Paste or Copy. Locking removes sensitive state from the visible workspace and logical service session; it does not guarantee physical memory zeroing or removal of clipboard/history/other copies.

Protected output still includes retained fields, context and linkable tokens. Pseudonymization is reversible and does not guarantee anonymity. Restored output is sensitive. Review data and issues before sharing.

The language preference translates Bael controls and messages; user text, cells, project names, tokens and persisted identifiers are not translated. Public fixtures and screenshots contain fictional data. Never attach real documents, vaults, backups or keys to issues.

See [security](../SECURITY.en.md) and [limits](LIMITATIONS.en.md) for implementation boundaries. A local signed build and passing tests do not constitute an independent comprehensive security audit.
