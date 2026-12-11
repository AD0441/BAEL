# Bael 0.6.0 security

[Español](SECURITY.md)

Protected assets include original identifiers, reversible mappings, keys and restored data. Trust boundaries include user files/text, external AI responses, ZIP/XML containers, Keychain and selected export destinations.

Implemented controls include AES-256-GCM with authenticated envelope identity/version, cryptographic randomness, non-synchronizing Keychain keys, independent backup keys, App Sandbox without network capability, bounded in-memory parsing, no filesystem ZIP extraction, and rejection of traversal, symlinks, duplicate entries, entities/DOCTYPE, formulas and unsupported types. CRC is checked. Output workbooks are built from six new parts. IDs and row tokens are checked, with explicit review before delivery.

Mappings are saved before results become available. Cancellation locks both UI and service session. Fingerprints detect ordinary external vault changes; file reads compare metadata and size. These are not adversarial multi-process transactions. Use one instance per vault.

No guarantee of anonymity, physical zeroing, secure deletion, absence of defects or semantic correctness of external analysis is made. Developer ID, notarization, Keychain update migration and independent comprehensive security review remain pending for signed public distribution.

ZIPFoundation 0.9.20 is pinned and its MIT license included. The [path traversal advisory](https://github.com/advisories/GHSA-c2cc-3569-6jh2), rechecked on 2026-12-05, affects versions through 0.9.17 and lists 0.9.18 as patched. Bael uses a later version and does not extract entries to filesystem paths. This bounded check does not establish absence of other vulnerabilities.

Report issues through the [private security channel](https://github.com/AD0441/BAEL/security/advisories/new) when enabled. Never post real files, mappings, vaults, backups or keys in public issues. [Privacy](docs/PRIVACY.en.md) · [Limits](docs/LIMITATIONS.en.md).

Locations 0.3: native panels and app-scoped bookmarks grant selected-file access retained per session. New files are created exclusively, without replacing or following destination symlinks, using mode 0600. Relocation verifies content and fingerprints before removing the source; no cross-volume atomic transaction is claimed. Recents contain visible names/paths and bookmarks, never keys or original document contents.


Inspection and technical JSON in 0.5.0 are descriptive, unsigned evidence. They do not replace security audits or legal assessment. The scoped internal baseline review and pending work are documented in docs/BASELINE_REVIEW_0.5.md.

Session security 0.6.0 adds fresh macOS device-owner authorization for sensitive actions, inactivity locking and confirmed forgetting of recent metadata only. No encryption, vault format or Keychain ACL changes. [Scope and evidence](docs/SESSION_SECURITY.en.md).
