# Closure design review · Bael 0.7.0

Updated 2026-12-12 · Debug 0.7.0/build 11 captures · [Español](CLOSURE_DESIGN_REVIEW.md).

The fresh finish review returns **`disposition: ship` scoped to R1/R2/R3 and the two additional shared-key and unsaved-history states**. This is a visual finding. The Debug 10 native functional cycle already passed and is documented separately; captures do not replace it.

## Scope and outcome

Bael is a general-purpose, local, offline tool for reversible pseudonymization. Customers, staff, research and teaching are examples; the teacher generator remains an optional external integration. The extension continues the approved A composition defined in [DESIGN.md](../DESIGN.md): central document, right inspector and persistent delivery. It preserves the family, seal, original app icon, SF Symbols and native controls, ES/EN, Light/Dark/System, the literal credit “Creado por Sebastián Pastén F.” and [Ko-fi](https://ko-fi.com/C0C51WQ1T0).

| Finding or state | Fix and scoped outcome |
| --- | --- |
| R1 · blank window | A native `Label` replaces the rigid notice in `StatusMessage`. Content is visible again; the confirmed failure occurred on 2026-12-11 while the session was unlocked. |
| R2 · content outside the available area | `NavigationSplitView` columns and the detail `Group` accept `minHeight: 0`. An explicit delivery footer keeps the caution, review and save controls outside the scroll view. Work scenes show content and complete notices, including those captured at the minimum 940×640 pt layout (940×692 pt with chrome). Help is legible. |
| R3 · evidence scope | The record acknowledges the actual defect and separates its visual repair, the completed native functional cycle and the limits those checks do not cover. |
| Shared key in v1 format | The [Spanish/light capture](evidence/closure-0.7/native/legacy-key-guard-es-light.png) shows the option to include the vault and its shared key in deletion disabled. Both notices are legible: an older copy may share the current vault's key, and deleting that key prevents restoration of every vault and copy using it, including unselected ones. Independently keyed backups and external documents may remain. |
| Restoration with unsaved history | The [English/dark minimum-size capture](evidence/closure-0.7/native/history-warning-en-minimum-dark.png) shows the result and the warning that history could not be saved and the vault remains unchanged. The human-review caution, review checkbox and “Save result…” remain complete; saving is disabled while review is unchecked. |

Notices retain text, symbols and explicit scope: identification through context before sharing, and human review of restored data and reports. A green state confirms only the stated check. The two new states preserve that hierarchy and show no new visual regressions within the reviewed scope. The explicit footer implements the existing persistent-delivery rule; it introduces no new visual direction. `DESIGN.md` and `.impeccable/design.json` remain unchanged.

## Visual provenance

The earlier pass inspected eleven states: six management states, protection in Spanish/light and English/dark at minimum size, restoration in English/dark, a Spanish batch at minimum size and help. The final review added inspection of the two states linked above. This documentation pass read PRODUCT, DESIGN, BRIEF, the STATUS/VALIDATION headers, the native record and functional records, and inspected those two new PNGs; it did not run the app or create captures.

The thirteen current captures are in the versioned [native evidence folder](evidence/closure-0.7/native/README.md). [capture-run.json](evidence/closure-0.7/native/capture-run.json) identifies a single Debug 0.7.0/build 11 by SHA-256 `dfdd65eec1cf5e4fadc6933169696fa0f8464d8641001163b76c1f714229fd69`: twelve WindowServer captures and a 660×470 px AppKit help bitmap from the same pass. Data and states are synthetic; `functionalAcceptance: false` describes this visual pass. The historical blank-window capture is outside those thirteen images.

## Completed functional evidence and limits

The user explicitly resumed the native cycle and completed real authorization after the first cancellation. In Debug 10, [creation](evidence/closure-0.7/native/lifecycle-create.json) checks a single-file grant through NSSavePanel, protection/commit with that grant, an inventoried export, a persisted bookmark and denied sibling-file writing. [Reopening](evidence/closure-0.7/native/lifecycle-reopen.json) checks the bookmark across processes, restoration through AppModel with real system authorization, a subsequent commit, a verified and inventoried backup, recovery retaining mappings while clearing file authority, and deletion of the synthetic fixtures and keys. [Compatibility](evidence/closure-0.7/native/lifecycle-legacy.json) checks a native folder grant without changing v1 vault bytes, an exact copy, restorable mappings and cleanup of the fixture, its copy and key.

This is specific functional evidence, distinct from prepared captures. It does not record every physical prompt for every action or turn final guards into new manual checks of every route. Test and guard coverage is recorded in [VALIDATION.md](VALIDATION.md); this pass did not rerun it or independently approve the final code review.

The five [native keyboard checks](evidence/closure-0.7/native/keyboard.json) pass on synthetic UI. They do not establish a complete focus or VoiceOver journey. The lead agent records packaging, CI and installation in [STATUS.md](STATUS.md) and [VALIDATION.md](VALIDATION.md); this finding does not establish those milestones, a merge or a final tag. Apple Developer, Developer ID, notarization and commercial release are deferred. This finding certifies neither anonymity, comprehensive security, legal compliance nor distribution readiness.
