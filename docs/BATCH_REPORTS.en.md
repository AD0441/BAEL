# Restore AI report batches

[Español](BATCH_REPORTS.md)

Bael 0.4.1 accepts Word folders created by any AI without requiring a manifest or a specific generator. The vault used to protect the Excel file contains the mappings needed to restore its tokens.

## Regular workflow

1. Create a project, such as TEST, and save its `TEST.bael` vault wherever you choose.
2. Protect the Excel file by tokenizing data you will need to recover, then save the new workbook. Removing a column does not provide its contents to the AI.
3. Give only the protected Excel file to the AI. Ask for Word (.docx) reports preserving every complete token without translating, shortening or reassigning it. Keep the vault and keys on your Mac.
4. Open the same vault in Bael → Reports and choose the Word folder, including subfolders. You do not need to find or create `bael-manifest.json`.
5. Choose an output location outside the input folder. Bael creates a new private folder, restores exact matches and optionally generates PDFs from restored Word documents. Review outcomes and attribution before sharing.

Without a manifest, Bael creates its own temporary file/hash snapshot when you choose the folder, allowing it to detect changes before restoration. No RUT, NRC, period or single-person report structure is assumed. Documents containing unknown or altered tokens are not exported. Documents without tokens are reported separately and are not presented as restored. Complete tokens in filenames are restored; a stable suffix prevents overwrites. Subfolders are retained.

Exact substitution does not validate AI conclusions or detect a valid token cited in another person's context. Review is required. Input PDFs are ignored; new PDFs are generated after restoring Word documents.

## Optional teacher-report generator

The remaining sections describe the teacher generator's profile and manifest. This is optional for Word documents from another AI. When a manifest is present, Bael retains vault, hash and identity checks; an invalid manifest is never silently ignored.

## Prepare the Excel file

1. Open the vault you will retain for the entire workflow.
2. In Protect → Excel, tokenize **Rut Docente** as RUT, **Nombre Docente** as Person and **NRC** as Value or Fragment. Keep these columns available as tokens rather than removing them.
3. Keep periods, question codes and counts readable for calculation. Explicitly decide how to treat campus, unit and course fields based on contextual identification risks.
4. Process, review and save the protected Excel file. Choose **Save optional teacher-generator profile…** to save `bael-profile.json`.

The profile contains original header labels, exchange aliases, treatments and the vault ID. It contains no original cell values or keys. Review header labels before sharing them too.

## Generate tokenized Word documents

The `generar-informes-docentes-uss` skill now accepts `--bael-profile`. Ask it to generate Word reports from your protected Excel file and profile, keeping all tokens and returning the batch manifest.

```sh
python scripts/generate_teacher_feedback_reports.py \
  --input protected.xlsx --sheet 'Datos protegidos' \
  --bael-profile bael-profile.json --output protected-batch
```

The generator retains its weighted calculations. Each teacher/period has one report including all NRCs; RUT distinguishes homonyms. A RUT associated with multiple names is rejected. Reports use UUID filenames in an opaque `informes` folder so sanitizing a name cannot damage token delimiters. `informes_docentes/bael-manifest.json` records each file, SHA-256 hash, person, RUT, NRCs and period using tokens.

Protected mode rejects `--pdf`, comments and email drafts: restore Word documents first. Historical comparisons require `--bael-previous-profile`, the same vault, treatments and header schema. Normalize both source workbooks before protecting them; tokens from different header positions, labels or projects are not assumed to match.

The reusable adapter and generator patch live under `integrations/teacher-reports/`. Bael itself needs no Python, Office or LibreOffice installation to restore Word documents and create PDFs. The separate generator uses its usual Python environment.

## Restore a teacher-generator folder

1. Open the same vault and select **Reports**.
2. Choose the `informes_docentes` folder containing the manifest and Word subfolders.
3. Review the report count, choose whether to create PDFs, and acknowledge that output contains restored personal data.
4. Choose a parent folder outside the input folder. Bael creates a new private `Bael-restaurado-<UUID>` directory, preserving subfolders and adding the restored name, period and report ID to filenames.
5. Review the summary and documents. **Show results folder** opens the destination in Finder.

Bael checks each file hash and vault. Person, RUT and NRC must occur in the same vault records, and identity tokens must appear in the document body. Changed files or incompatible identities are errors. Documents with unknown references are listed but not exported. A document error does not stop other reports. The manifest checks consistency; it is neither a third-party signature nor proof that the report's conclusions were attributed correctly.

`bael-summary.json` contains local outcomes, counts, filenames and issues. Output and its summary are sensitive. Cancellation stops between operations, retains completed documents and writes the summary; it does not roll back completed work. Input files are never overwritten. App-package backups do not back up report output.

## Word and PDF

Restoration edits OOXML text nodes without rebuilding styles, tables, sections or images. It restores tokens split across runs inside a paragraph, including body text, tables, headers, footers, comments and notes using supported Word text. It does not perform OCR or restore identifiers drawn inside images.

PDFs are generated **after** DOCX restoration using macOS AppKit/TextKit. The generator's inline PNG/JPEG images and page breaks are retained, with text coverage checked before saving. White table-header text becomes readable when AppKit omits Word shading. Simple text headers/footers are added as PDF annotations; complex header/footer images, fields or variants require a complete Word converter. Layout, colors, widths and pagination can differ from Microsoft Word/LibreOffice. The DOCX remains the authoritative editable document.

If the renderer cannot handle an image, omits text or fails to compose a document, Bael retains the restored Word and records a PDF error. It does not silently deliver an incomplete PDF. For exact Office-template layout, convert the restored Word documents using Word or LibreOffice and review pagination.

## Limits

Up to 1,000 Word documents per folder or manifest, 256 MB of compressed documents in total, 16 MB per DOCX, 1,024 ZIP parts, 64 MB expanded and 16 MB per part. XML depth, nodes and processing time are bounded. Folder discovery without a manifest is limited to 10,000 entries and 12 levels; choose a specific report folder. Hidden files and temporary Word files (~$) are ignored. PDF supports up to 100 inline PNG/JPEG images in separate paragraphs per document, 20 million pixels per image, and 1,000 pages. Macros, embedded objects, digital signatures invalidated by editing, XML entities, external links, unsafe paths and symbolic links are rejected. Office features outside the supported subset need another local converter.

Pseudonymization is not anonymization. The original Excel file alone cannot reconstruct random tokens: retain the vault and an encrypted backup, storing its recovery key separately.

## Session authorization

Bael 0.6 requests one macOS authorization before restoring the entire batch, before creating its output folder. Inactivity may cancel long operations and hide UI results. Completed documents and the summary remain at the chosen destination. [Settings and scope](SESSION_SECURITY.en.md).
