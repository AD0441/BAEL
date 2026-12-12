# Bael 0.7.0 security

[Español](SECURITY.md)

Protected assets include original identifiers, reversible mappings, keys and restored data. Trust boundaries include user files/text, external AI responses, ZIP/XML containers, Keychain and selected export destinations.

Implemented controls include AES-256-GCM with authenticated envelope identity/version, cryptographic randomness, non-synchronizing Keychain keys, independent backup keys, App Sandbox without network capability, bounded in-memory parsing, no filesystem ZIP extraction, and rejection of traversal, symlinks, duplicate entries, entities/DOCTYPE, formulas and unsupported types. CRC is checked. Output workbooks are built from six new parts. IDs and row tokens are checked, with explicit review before delivery.

Mappings are saved before results become available. Cancellation locks both UI and service session. Fingerprints detect ordinary external vault changes; file reads compare metadata and size. These are not adversarial multi-process transactions. Use one instance per vault.

No guarantee of anonymity, physical zeroing, secure deletion, absence of defects or semantic correctness of external analysis is made. Developer ID, notarization, Keychain update migration and independent comprehensive security review remain pending for signed public distribution.

ZIPFoundation 0.9.21 is pinned and its MIT license included. The [path traversal advisory](https://github.com/advisories/GHSA-c2cc-3569-6jh2), rechecked on 2026-12-05, affects versions through 0.9.17 and lists 0.9.18 as patched. Bael uses a later version and does not extract entries to filesystem paths. This bounded check does not establish absence of other vulnerabilities.

Report issues through the [private security channel](https://github.com/AD0441/BAEL/security/advisories/new) when enabled. Never post real files, mappings, vaults, backups or keys in public issues. [Privacy](docs/PRIVACY.en.md) · [Limits](docs/LIMITATIONS.en.md).

Locations 0.3: native panels and app-scoped bookmarks grant selected-file access retained per session. New files are created exclusively, without replacing or following destination symlinks, using mode 0600. Relocation verifies content and fingerprints before removing the source; no cross-volume atomic transaction is claimed. Recents contain visible names/paths and bookmarks, never keys or original document contents.


Inspection and technical JSON in 0.5.0 are descriptive, unsigned evidence. They do not replace security audits or legal assessment. The scoped internal baseline review and pending work are documented in docs/BASELINE_REVIEW_0.5.md.

Session security 0.6.0 adds fresh macOS device-owner authorization for sensitive actions, inactivity locking and confirmed forgetting of recent metadata only. No encryption, vault format or Keychain ACL changes. [Scope and evidence](docs/SESSION_SECURITY.en.md).


## Project management 0.7.0

The version-2 encrypted payload includes treatment metadata, file references, bounded history and restriction states. A legacy compatibility copy is created before the first converted write, using the existing key. It is distinct from an independent-key portable backup. Old clients reject the new payload rather than dropping controls. Recovery clears the original file inventory and keeps authenticated project provenance for manifests.

Fresh device-owner authorization covers original-data lookup, extracts, decisions and deletion. Exact previews are revalidated, shared references require explicit scope confirmation and whole-record ambiguities are refused. Restricted tokens cannot be restored through text, tables or Word. Files are checked by content and identity, with no-follow file descriptors and a pinned parent directory; checked deletion and Keychain results expose partial failures. This is not an adversarial multi-process transaction or physical-erasure guarantee.

[ZIPFoundation 0.9.21](https://github.com/weichsel/ZIPFoundation/releases/tag/0.9.21), reviewed on 2026-12-11, fixes malformed-archive crashes/loops and a consumer-buffer use-after-free, in addition to symlink handling. The exact commit is locked and its current MIT license included. Bounded source/advisory review does not establish absence of vulnerabilities. New functional tests and remaining native checks are recorded in VALIDATION; no comprehensive independent security audit is claimed.
