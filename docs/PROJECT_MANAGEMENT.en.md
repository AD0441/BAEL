# Project management

[Español](PROJECT_MANAGEMENT.md)

Bael 0.7.0 adds **Management** beside Vault and Options. Open a project to use Treatment file, Files, Data, History and Scope. Processing stays on this Mac; Bael does not send data to an AI provider.

## Treatment file and retention

The treatment file records the controller, contact, purpose, declared legal basis and recipients, plus an optional review or retention date. These declarations stay encrypted inside the vault, outside the protected spreadsheet and shareable technical report. Each text field allows up to 16,000 bytes.

The organization determines and validates the declarations. A completed treatment file does not establish lawfulness. The date belongs to the project and is checked on opening and updating; it differs from Recents’ last-opening reminder and never deletes data automatically.

## Files and deletion

During persistent sessions Bael registers created outputs and backups using encrypted access references, locations, file identities and hashes. It does not scan the disk or automatically register original input files. Older outputs and copies made by other apps are not discovered automatically.

Explicitly link an output or backup when needed, never an original. Review changed or moved files before linking them again. **Remove from inventory** removes only the reference; the file remains. **Forget Recents** removes navigation metadata only. Neither operation deletes the underlying data.

Select registered files and, optionally, the vault and its key. A separate confirmation and fresh macOS authorization precede deletion. Bael verifies content and identity and rejects symbolic links, substituted files and inaccessible targets. Linked files are limited to 128 MB. The inventory allows up to 5,000 references, subject to the 8 MB encrypted management budget and 32 MB vault budget.

If a selected output fails, the vault is kept. Already deleted items stay deleted. The Keychain key is removed only after vault removal, and the outcome is checked. Partial failure is not reported as complete deletion. An optional minimal summary contains counts and status without names, paths or original values. This is neither guaranteed physical erasure nor a transaction against hostile concurrent processes.

Unselected backups, outputs, snapshots and external copies may remain. Removing a key can make other copies using it inaccessible. The organization determines retention periods and exceptions.

## Data: assistance with requests

Search for an exact value, token or `_SAFE_ID` within the open vault. Lookup requires macOS authorization. The vault contains mappings and removed fields, not every original column or a global person index.

Select a result and review affected records. Repeated names or shared tokens do not establish identity. Acting on a shared reference requires explicit confirmation of every use. Whole-record actions are rejected when references are shared with other records; select specific fields to avoid affecting others.

- **Correct** changes the stored value while preserving its token and data type. A collision with another mapping in the same field is rejected. Identities are never merged automatically and delivered reports are not rewritten.
- **Block** prevents ordinary processing of affected records or references. Text, tables and Word respect the state. Restoration containing them fails explicitly even if a category was deselected. Select the `_SAFE_ID` to block a removed field’s record.
- **Unblock** checks dependencies on other blocked records.
- **Erase** removes the selected mapping, removed field or record. Revoked tokens cannot be restored from this vault. Erasure cannot be undone from this copy.
- **Export selection** creates sensitive JSON containing selected values. A record extract includes only its stored fields, without values from other records sharing a token. Review it before delivery.

Changes require confirmation and fresh system authorization, invalidate prepared outputs and revalidate the selection. The organization verifies identity and request eligibility, responds, and manages external documents and backups. Recovering an earlier backup can also recover earlier data or states; erasure does not propagate to that copy automatically.

## History and warnings

Encrypted history retains the latest 1,000 actions; the screen shows the latest 100. Events contain action, date, result, count and version, without original values, tokens, paths or keys. It is a bounded local history, not a signed or tamper-proof forensic audit. Deleting the vault can delete its history. Export is explicit and authorized.

Before sharing, a warning explains contextual reidentification through retained fields and free text. After restoration, Bael asks for human review of names, identifiers, attribution and conclusions. It restores exact tokens, not the truth of AI-generated content. Exported Word, PDF, extracts and history are outside vault encryption.

## Compatibility and recovery

AES-256-GCM and the existing Keychain remain. The vault payload becomes version 2 so older apps cannot rewrite it while ignoring new controls. Merely opening an older vault does not convert it. Before the first converted save, an encrypted version-1 copy is preserved beside the file and registered as a pre-upgrade vault.

That copy uses the same Keychain key. It supports returning to the previous app but does not replace a portable backup with an independent key. Deleting the key also affects that copy. A failed compatibility copy must not be treated as a completed conversion.

Backup recovery preserves tokens, treatment information and states, accepts original manifests from the same project’s recorded provenance and creates a new identity and key. It clears the original project’s inventory, so the recovered project cannot delete those files. Unrelated manifests remain rejected.

See [privacy](PRIVACY.en.md), [limitations](LIMITATIONS.en.md), [institutional readiness](INSTITUTIONAL_READINESS.en.md) and [validation](VALIDATION.md) for executed checks and remaining work.

The tool is general-purpose. Teacher reporting is an optional example; no RUT, NRC, reporting period or academic schema is required to use it.

If a backup is saved and verified but inventory/history registration fails, Bael keeps the recoverable copy, displays its key and warns about the partial result. A bookkeeping failure must not leave you without a recovery key. Reopen the project and review the inventory before continuing.

Before opening a legacy vault for updates, Bael asks you to authorize its containing folder so it can preserve the encrypted compatibility copy. This does not change the default vault folder or convert the file on opening. Cancelling or choosing a different folder closes the new session and clears previously prepared data. Relocating a legacy vault preserves its compatible copy before conversion and movement.

Earlier-format vaults cannot delete their key from that session: the key may be shared with the current vault. Remove an earlier copy as a registered file from the current project. Key-deletion confirmation warns that it affects every dependent copy, including unselected copies. If only history persistence fails due to capacity or permissions, authorized restoration remains available with a warning; restrictions, cancellation and external ciphertext changes are still enforced.
