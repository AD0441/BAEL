# Bael Options

[Español](OPTIONS.md)

Open **Options** in the sidebar or **Bael → Settings…** with `⌘,`. Both entries share the same preferences.

- **Language:** Español or English. Bael’s controls, messages, errors and help change immediately and the choice persists after reopening. System panels and menus may follow the macOS language.
- **Appearance:** System, Light or Dark. System follows your Mac’s preference.
- **Capacity:** read-only values from the engine’s limits: 200,000 input positions, 128 columns and 20,000 rows, including headers. Empty cells within the data rectangle count. Output reserves extra space for `_SAFE_ID`. Byte, time and vault budgets also apply; these are not controls to disable safeguards.
- **Privacy:** local processing and clipboard access by explicit action. Backups are created in Vault and need their independent recovery key.
- **About:** version, philosophy, authorship and voluntary Ko-fi support.

Changing language does not translate project names, cells, entered text or existing files. Tokens, `_SAFE_ID` and aliases such as `Campo 1 · Persona` retain their format so restoration works with either UI language. Do not rename these aliases in external responses.

Opening Options keeps the current processing mode’s work. Switching between Protect and Restore invalidates the old preview to avoid delivering a result under the wrong purpose. Long content remains accessible by scrolling, including at the minimum window size.

![Options in English, Dark appearance](evidence/design-a-0.6/security-en-dark.png)

## Projects and vaults
Choose the default folder used by Create project and Open vault, show it in Finder and look up earlier projects. When a vault is open, show its file or change its name and location. The preferred folder does not move files by itself. [Projects and keys guide](PROJECTS.en.md).

## Categories and help · 0.6.0

General contains language and appearance; Projects contains folders and vault access; Security contains inactivity locking and system authorization; Retention contains recent review/history controls; About contains version, capacity, privacy, authorship and Ko-fi. “?” icons open native explanatory popovers, with keyboard activation and a close action. [Session guide](SESSION_SECURITY.en.md).
