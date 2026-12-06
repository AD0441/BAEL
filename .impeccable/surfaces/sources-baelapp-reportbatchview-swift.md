---
version: 1
slug: "sources-baelapp-reportbatchview-swift"
primary_target: "Sources/BaelApp/ReportBatchView.swift"
related_targets: ["Sources/BaelApp/AppModel.swift"]
---

# Word de IA sin manifiesto

## Scope and mode
Operate. Correction of the inherited native Reports surface for Bael 0.4.1. Preserve DESIGN.md and sidecar. The user clarified the intended workflow: protect Excel into TEST.bael + a protected workbook, let any external AI create Word reports, then restore using the same vault. No external manifest is required.

## Audience and task
The user must choose the AI's Word folder directly, including subfolders. Keep TEST.bael and its keys local. Show count, optional PDFs, restored-data consent and a new output directory. RUT/NRC/period are not prerequisites for generic Word.

## Structure
Inherit sidebar, petroleum accent, semantic backgrounds, system typography, controls and scrolling column. Change the explanatory copy and loaded-batch scope only. Preserve optional manifest checks for the specialized teacher generator.

## First viewport
At 1280×850 and 940×640, make current project and Word-folder action understandable. Loaded state clearly says that a manifest is not required; normal scroll reaches output action. Spanish/light and English/dark remain supported.

## Signature interaction and motion
Choose Word folder → review count and matching scope → consent → restore in a new folder → review restored/unknown/no-token outcomes. Cancel stays in the shared status bar. Native motion only, no new animations.

## Proof and limits
Synthetic captures show generic loaded batch, mixed outcomes including a no-token document, minimum English loaded and empty states. No private data or real user vaults in captures. Exact token replacement cannot validate AI attribution. Word with unknown tokens is blocked; zero-token documents are not falsely presented as restored. No new seed or comp for this local correction. No claim of full a11y/security/Office-layout certification.
