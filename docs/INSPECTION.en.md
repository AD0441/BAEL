# Inspection and technical report

[Español](INSPECTION.md)

Starting with Bael 0.5.0, **Protect** inspects the complete text or Excel output after saving mappings to the vault. The preview remains a sample; inspection covers all exportable values, including retained headers.

1. Prepare protection. **Inspect before sharing** appears below the preview.
2. Review possible emails, formatted Chilean RUT IDs and Chilean mobiles that remain visible. These are pattern matches; existence and RUT check digits are not validated. Names, sensitive data and indirect identifiers need human review.
3. For Excel, review records, tokenized/removed values and treatments by column number. Nonempty counts exclude blanks and empty text; tokenized empty text still counts as an emitted token. Generated record IDs are excluded from original-content scanning.
4. Change rules or treatments and prepare protection again if needed. Changes invalidate the previous review and evidence. Zero matches does not guarantee anonymity.
5. Confirm review and save or copy. **Save technical report…** then exports JSON to a chosen destination. No automatic audit history is retained.

XLSX output is a new sheet of approved values. Comments, objects, personal properties and other original ZIP sheets are not copied. This is not a general document cleaner or an audit of every original metadata field. Existing rejection of formulas, errors and incompatible content remains.

## JSON contents

Schema/app version, random operation UUID, UTC delivery date, output type, counts, numbered-column treatments, findings, declared scope, byte count and output SHA-256. Field codes stay stable in either language. It contains no cells, person/project/file/column names, paths, tokens, vault IDs or keys. Counts and hashes remain metadata; decide who should receive them.

`verifiedFile` means the same written bytes were read back before issuing the record. `clipboardUTF8` describes the UTF-8 text supplied to the clipboard; it does not verify a file or what another application later pastes. Later file changes do not update this report.

The record is descriptive and **unsigned**. A hash compares a file against a trusted reference; someone could alter both. It does not prove tamper resistance, anonymity, institutional authorization or legal compliance. Restored Word batches keep their separate summary.

## Increment scope

No network/AI calls or changes to vault encryption or keys. Statistical risk, irreversible generalization, Touch ID, inactivity locking and automatic deletion are separate future increments. See VALIDATION.md and LIMITATIONS.en.md.
