# Spanish localization review for 1.8.0

## Current translator handoff

Prepared on 28 November 2026. Send only `outputs/ghostwriter-spanish-followup-simple-2026-11-28/ghostWriter-Spanish-followup.xlsx` to Jose María Ortiz and Mónica Montes.

The workbook contains 379 outstanding entries: 293 on Interface and 86 on Help. It has five columns: Item and context, English, Spanish, Status, and Feedback. Translators edit Spanish directly, choose Approved, Changed, or Question, and use Feedback for questions. Every entry has a draft. The workbook uses native tables and status lists, with no hidden metadata, frozen panes, or filter buttons.

The handoff excludes 552 approved catalog translations and all 98 nonblank approved Welcome lines. The current Welcome source matches that reviewed content, so there is no Welcome sheet. Eleven language-independent syntax or proper-name entries need no translator decision. Thirty-six obsolete catalog entries are excluded. Current Help passages are reviewed once and can supply both native Help and the future Spanish bundled manual.

The original returned workbook, September draft package, and email decisions remain unchanged. The later package supplies drafts, not new evidence of translator approval. Catalog metadata saying translated is not treated as proof of approval when the returned workbook still says Needs review.

## Confirmed email decisions

- Dismiss: Ocultar.
- Editing: Edición.
- Rounded: Redondeada.
- Friendly Haunting Received: ¡Aparición amistosa recibida!
- Friendly hauntings: Apariciones amistosas.
- Acknowledgment names: Jose María Ortiz and Mónica Montes.

These decisions are not asked again. The complete support explanation and the newer acknowledgment sentence still need wording review. Their context notes distinguish the already-agreed terminology and names from the sentences being reviewed.

The earlier workbook approved Medio for the editor verbosity setting called Light. That approval is mapped to the new context-specific key `editorVerbosity.light`. The separate Light appearance theme is included with a Claro draft and an explicit appearance context. Medio is not reused for the light color theme.

## Local mapping and validation

Keep `review.json` and `drafts.json` in the handoff directory locally. They contain source snapshots, approved translations, excluded entries, and the mapping needed to reconcile the returned workbook. They are not translator attachments. Numbered item labels and English source identify each row, so row sorting does not change its identity.

The draft overrides preserve the newly prepared Spanish wording. Rebuilding the snapshot uses the current catalog, the original returned workbook, recorded email decisions, and exact matching drafts from the September package:

```sh
python3 Scripts/prepare-spanish-followup.py
node Scripts/build-spanish-followup.mjs outputs/ghostwriter-spanish-followup-simple-2026-11-28
```

The preparation and validation scripts require openpyxl. The workbook builder requires the bundled @oai/artifact-tool package. The builder's optional second argument is a preview directory.

Check a returned workbook without importing it:

```sh
python3 Scripts/validate-spanish-followup.py returned-workbook.xlsx
python3 Scripts/test-spanish-followup.py
```

The validator rejects unknown or duplicate items, missing rows, edited English or context, formulas, empty translations, invalid status values, placeholder changes, and changed protected Markdown syntax. It also checks that the corresponding app source and Spanish value still match the handoff snapshot. Source changes must be reconciled before import.

The prepared workbook passed validation for all 379 entries. Eight focused tests cover review edits, sorting, validation failures, catalog coverage, approval exclusions, and the separate Light contexts. Both sheets and their longest passages were rendered and visually checked. Spoken spreadsheet navigation has not been tested.

## After the workbook returns

1. Reconcile returned approvals and corrections with the snapshot. Keep unanswered questions pending.
2. Import approved text into the Spanish catalog. Also restore the two already-approved values currently absent from their active catalog keys: editorVerbosity.light and the paragraph about pressing Return twice. These require no further translator review.
3. Generate a complete Spanish Help manual using the approved catalog and preserve the reviewed Spanish Welcome document. The current project has no Spanish bundled Help manual.
4. Recheck placeholders, Markdown, terminology, resource compilation, and the app's Spanish interface on a device. The project still lists `*/es.lproj/*` under excluded source files. Review that configuration and the actual built bundle before enabling a complete Spanish release.

Spanish braille testing remains focused on grade 1. Grade 2 has not received a full translator braille review. Text approval does not establish braille-output or VoiceOver behavior.

## Scope of this handoff

This preparation does not import the new workbook drafts or change app resources. The 17 strings from the preceding Spanish follow-up remain in the catalog with needs_review metadata and are included here for review. Full Spanish localization remains pending the returned language review, integration, and device checks.
