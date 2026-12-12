<div align="center">
  <img src="Resources/Brand/icon-256.png" width="112" alt="Bael icon">
  <h1>BAEL</h1>
  <p><strong>Protect the data. Recover its context.</strong></p>
  <p>Reversible pseudonymization of Excel and text on your Mac.</p>
  <p>
    <img alt="macOS 14 or later" src="https://img.shields.io/badge/macOS-14%2B-183B4A?style=flat-square&amp;logo=apple&amp;logoColor=white">
    <img alt="Apple Silicon" src="https://img.shields.io/badge/Apple_Silicon-arm64-365D72?style=flat-square">
    <img alt="Source 0.7.0" src="https://img.shields.io/badge/source-0.7.0-58616B?style=flat-square">
    <img alt="AGPL-3.0 license" src="https://img.shields.io/badge/license-AGPL--3.0-58616B?style=flat-square">
  </p>
  <p><a href="README.md">Español</a> · <strong>English</strong> · <a href="#getting-started">Get started</a> · <a href="docs/OPTIONS.en.md">Options</a> · <a href="https://ko-fi.com/C0C51WQ1T0">Support</a></p>
</div>

![Bael: reversible privacy for Excel and text on your Mac](docs/assets/promo/photographic-cover.en.png)

*AI-generated promotional composition based on Bael’s identity and a synthetic screenshot. [Provenance](docs/assets/promo/photographic-cover.md). The screenshots under “In use” show the real app.*

**Bael** prepares Excel files and text for analysis with external tools. It replaces identifiers with tokens, stores their mappings in an encrypted local vault, and restores them afterward. Table tokens can also be restored inside a narrative report.

**Creado por Sebastián Pastén F.** Native tools, local processing and voluntary support, following the visual family of [METATRON](https://github.com/AD0441/METATRON), [NABERIUS](https://github.com/AD0441/NABERIUS), [PAIMON](https://github.com/AD0441/PAIMON), [VAPULA](https://github.com/AD0441/VAPULA), [RAZIEL](https://github.com/AD0441/RAZIEL) and [ASTAROTH](https://github.com/AD0441/ASTAROTH).

**0.7.0 · build 11 · local delivery.** Encrypted treatment information, project retention review, registered output inventory and checked deletion. Project-local lookup, selected extracts, correction, blocking and erasure, plus bounded technical history. Contextual identification and human-review warnings clarify what the tool checks and what the organization decides. Native lifecycle completed, 103 Debug/Release tests passed and installation verified in Applications; [evidence and limits](docs/VALIDATION.md). Offline TXT/XLSX and Word/PDF restoration, Spanish/English and the approved A layout remain. AGPL-3.0 source; ad hoc local package. Apple Developer, Developer ID, notarization and commercial publication are deferred. Tested on M1/macOS 27.3; macOS 14 remains an unverified deployment target.

## Simplicity with impact

**Focus on what matters.** Choose what to protect, review a copy and recover its context with your vault. Bael works offline, without accounts, telemetry or AI services. External analysis is a separate action you choose and perform outside Bael.

## What it supports

| Task | Result and scope |
| --- | --- |
| Protect text | Exact fragments; local suggestions for email, Chilean RUT IDs and mobile numbers. Names require manual selection. |
| Protect Excel | Keep, replace with token, or remove and retain columns. `_SAFE_ID` preserves each record’s identity. |
| Restore tables | Reordered/filtered rows and added analysis columns. Ambiguous IDs, changed headers and swapped record tokens are rejected. |
| Restore reports | Tokenized text and AI-created DOCX folders, without a required manifest. Local PDF after restoration, visible issues and intact input files. |
| Keep mappings | AES-256-GCM vault, Keychain key, reopening and backups with independent recovery keys. |
| Choose your workspace | Options with Spanish/English and System/Light/Dark, original icons and native macOS controls. |

## Getting started

1. Build and open Bael using the commands below. The local ZIP is `dist/Bael-0.7.0.zip`.
2. Create a project and choose its `.bael` filename and location. The default folder is configured in Options; the key is saved in Keychain.
3. In **Protect**, paste text and add exact fragments, or open an XLSX and choose treatments by column.
4. Select **Review protection**, inspect the result and confirm before copying or saving. The AI instructions help preserve tokens.
5. In **Restore**, open the response with the same vault and select categories. For Word documents, open **Reports** and choose the entire folder; no manifest is required.
6. In **Vault**, create an encrypted backup and store its recovery key separately.
7. In **Options**, choose language and appearance. Preferences persist; data, tokens and identifiers keep their content.

Start with the [fully synthetic Excel fixture](Tests/BaelTests/Fixtures/Registro-sintetico.xlsx): tokenize Nombre, remove RUT and keep Promedio/Asistencia. Its [independent generator](script/make_examples.py) does not use Bael’s writer. Load fictional example also provides text data. All public screenshots and fixtures use fictional data.

## In use

Entirely fictional business example: **Bruma Comercial**, with clients such as **Clara Modelo** and **Tomás Ejemplo**. No real customer data appears in these images.

![Implemented A layout with table, inspector and status messages](docs/evidence/design-a-0.6/excel-en-dark.png)

![Create a project and choose its location](docs/assets/screenshots/clients-0.4/new-project-es.png)

## Options

![Bael Options in English and Dark appearance](docs/evidence/design-a-0.6/security-en-dark.png)

The same section is available in the sidebar and **Bael → Settings…** (`⌘,`). It is organized into General, Projects, Security, Retention and About, with inactivity locking, system authorization and contextual “?” help. [Options guide](docs/OPTIONS.en.md) · [Projects, vaults and keys](docs/PROJECTS.en.md).

## Limits you should know

Pseudonymization is reversible and does not guarantee anonymity. Retained data and context may identify people. Bael does not verify an AI’s conclusions or the semantic attribution of a valid token in a report. Review before sharing.

Unencrypted XLSX only, one sheet per export, with unique headers in the first row. Output is a new data workbook; full original layout is not retained. Formulas, errors, hidden rows/columns and ambiguous custom date formats are rejected. Hidden sheets are omitted with a notice. Active content is not executed.

Original text: up to 2 MB and 500 rules. Results and restorable text: up to 4 MB. Excel input: up to 128 columns, 20,000 rows and 200,000 positions, including headers and empty cells. Output reserves up to 129 columns and 220,000 positions for `_SAFE_ID`. Byte, time and storage budgets also apply. [Full limits](docs/LIMITATIONS.en.md).

## Build and run

Requires macOS, Swift 6.2 or later and a compatible SDK. Initial ZIPFoundation resolution may require network access during development; the product works offline.

```sh
python3 script/check_localizations.py
./script/test.sh
./script/test.sh -c release
RELEASE=1 ./script/build_and_run.sh --build-only
./script/build_and_run.sh
```

The script builds and verifies the signature outside the synchronized Desktop, creates a ZIP and a `dist/Bael.app` symlink. If macOS removes the temporary copy, extract the ZIP or rebuild. It does not replace installed apps. Additional modes: `--verify`, `--debug`, `--logs`, `--telemetry`; the last reads local logs and does not transmit data.

The development machine uses SDK 26.5 to avoid a missing macro in another CLT installation. `BAEL_SDK` selects another compatible SDK without changing global configuration.

## Inspect before sharing

The complete output is checked for email, formatted RUT and Chilean mobile patterns. Review treatments, counts and possible identifiers still visible. After saving or copying, export optional technical JSON with output hash and counts, without originals or keys. Zero matches does not guarantee anonymity. [Guide and scope](docs/INSPECTION.en.md).

![Inspection of fictional client data](docs/evidence/design-a-0.6/excel-en-dark.png)

## Batch reports

Give only the protected Excel file to the AI and ask for Word documents preserving complete tokens. Open **Reports** with the same vault and choose the folder: no profile or manifest is required. Bael restores exact matches, generates PDFs afterward and saves a completion/issue summary. The teacher-generator profile and manifest remain optional. PDF layout uses macOS and may differ from Office. [Full guide](docs/BATCH_REPORTS.en.md).

![Batch reports with fictional data](docs/evidence/design-a-0.6/reports-en-dark.png)

## Install and retain backups

The [installation guide](docs/INSTALL.en.md) explains how to place Bael in Applications and retain the two newest versions in `Respaldos/`, with SHA-256. Installation is explicit and does not close a running session. App backups are separate from vault backups.

## Tests and documentation

76 tests in 20 suites pass in Debug and Release. They cover encryption, original integrity, restoration, Unicode, hostile input, localization, and synthetic tables with 116,886 and 200,000 positions. [Validation evidence](docs/VALIDATION.md) records what was executed and its limits.

[Options](docs/OPTIONS.en.md) · [Privacy](docs/PRIVACY.en.md) · [Security](SECURITY.en.md) · [Limits](docs/LIMITATIONS.en.md) · [Changes](CHANGELOG.en.md) · [Architecture, Spanish](docs/ARCHITECTURE.md) · [Design, Spanish](DESIGN.md)

## Source and support

[AGPL-3.0](LICENSE). ZIPFoundation retains its MIT license: [third-party notices](THIRD_PARTY_LICENSES.md). Use synthetic data only in issues and contributions. Never attach originals, vaults, backups or keys.

**Creado por Sebastián Pastén F.** · [Support on Ko-fi](https://ko-fi.com/C0C51WQ1T0)

## Session security and help

Options offers inactivity locking after 1/5/15/30 minutes. Restoration, batches, and creating or importing a backup request macOS authorization; a batch requests it once. Retention reminders cover up to ten recents without deleting files. [Session security guide](docs/SESSION_SECURITY.en.md).

“?” buttons explain treatments, tokens, `_SAFE_ID`, inspection and recovery. Green confirms only the stated check, not anonymity. Red marks issues to review or resolve; yellow indicates precautions.


## Project management

Open **Management** to record treatment information, review known files, assist with selected data requests and inspect technical history. [User guide](docs/PROJECT_MANAGEMENT.en.md) · [Institutional scope and readiness](docs/INSTITUTIONAL_READINESS.en.md).

Bael is general-purpose: customers, suppliers, staff, research and teaching are examples. The standard workflow requires no RUT, NRC, reporting period, academic profile or external generator.
