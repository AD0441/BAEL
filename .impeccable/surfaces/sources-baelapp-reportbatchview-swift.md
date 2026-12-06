---
version: 1
slug: "sources-baelapp-reportbatchview-swift"
primary_target: "Sources/BaelApp/ReportBatchView.swift"
related_targets: ["Sources/BaelApp/AppModel.swift"]
---

# Informes por lotes

## Scope and mode
Operate. Local extension of Bael's native macOS workspace. Target Sources/BaelApp/ReportBatchView.swift; associated AppModel and PDF bridge. Preserve DESIGN.md and its sidecar.

## Audience and task
The owner generates teacher reports from a protected Excel file and restores a whole folder with the original vault. The user has explicitly authorized the five-step workflow and inherited family appearance.

## Structure
Same native sidebar and semantic surfaces. One scrolling work column: project, explanation and short sequence, folder action, batch count/options/consent, restore action, summary with per-document outcomes and Finder access. No new visual world or decorative assets.

## First viewport
Make the correct vault, required manifest and next action findable immediately at 1280×850 and 940×640. Spanish/light and English/dark. Controls wrap vertically and content scrolls. Native keyboard focus.

## Signature interaction and motion
Choose reports, confirm sensitive output, restore into a new folder. Each completed document advances status; Cancel remains in the shared status bar. Native control motion only; no custom animations.

## Proof and limits
Synthetic captures include loaded batch, mixed result and minimum-size empty state. No private data. PDF layout can differ from Word; content and image checks are required, unknowns block DOCX output. Do not claim full accessibility/security certification or Office layout fidelity. No new seed: inherited local extension.
