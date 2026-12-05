# Batch report restoration · proposal

[Español](BATCH_REPORTS.md)

Status: design for a later module. Bael 0.3.0 restores XLSX and UTF-8 text; DOCX folder import and PDF editing are not implemented.

## Planned workflow

1. Protect the input with one vault. Tokenize names, personal IDs, course IDs or other required identifiers. Keep numeric measures needed for calculations. Removing a column excludes it from shared content; tokenize it when reports must cite its token.
2. Adapt the report generator with an explicit mapping from its expected fields to protected column aliases. Group by the stable person-identifier token and period. `_SAFE_ID` identifies a row, not a person spanning many rows.
3. Generate all Word files with intact tokens and a per-report manifest. The shareable manifest relates report IDs, tokens and files, without originals or keys. Use safe opaque filenames or preserve full tokens; do not strip delimiters during filename sanitization.
4. In Bael, choose the same vault, the entire Word folder and a new output folder. Review counts, report/person identity and unknown references. Restore documents and filenames locally.
5. Generate PDFs from the restored Word files with an available local converter, preserving folder structure. Direct string replacement in an already typeset PDF cannot safely accommodate different identifier lengths.
6. Deliver final files and a local record of completions, issues and failures. Never overwrite inputs or silently mix reports from other vaults.

## Integrity requirements

The original Excel alone cannot reconstruct random tokens: the creating vault holds token → original mappings and the key remains local. Current token scopes include column position and header, so different schemas/projects must not be assumed to produce identical tokens. Historical comparisons need a validated, normalized column profile before protection.

Word can split a token across text runs. The adapter must handle body text, tables, headers and footers while preserving valid structure and styles. Replacing raw XML is insufficient. Manifest identity and each report’s header must agree; exact substitution alone cannot detect every semantically misattributed conclusion.

Unknown tokens remain issues. Ambiguous identity, filename conflicts and unsupported files fail explicitly. No guessed originals. Final documents and logs containing originals are sensitive and stay out of Git and external services.

The generator needs explicit header mapping, preserved person-ID tokens in grouping, safe filenames and separate DOCX/PDF phases. A small synthetic batch must test fragmented Word tokens, homonyms, subfolders, incomplete files and non-overwriting output first. This proposal does not announce available DOCX/PDF batch support.
