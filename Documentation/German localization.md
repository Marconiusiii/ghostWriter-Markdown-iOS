# German localization

German interface and Help translations use standard German spelling with ß and informal "du". The final six wording items were approved by Jonas Pauchard on 30 November 2026 for both German and Swiss German. Translator approval is recorded separately from compilation and automated testing.

## German for Switzerland

The app also includes German (Switzerland), `de-CH`, using Swiss written German spelling and quotation marks. Apple selects the regional localization through the system's language preferences. German remains available as `de`.

The Swiss variant follows Jonas Pauchard's workbook suggestions: ss instead of ß, SS instead of capital ß, and Swiss quotation marks in prose. His follow-up corrects the integer limits to 150'000 and 4'096 in Swiss text. The generator converts those two reviewed numbers without reinterpreting decimals or version numbers. Code spans, fenced examples, placeholders, and Markdown syntax remain literal. Later German copy corrections use the same conventions; entries awaiting review retain that status in both variants.

Importing approved German corrections updates the Swiss string catalog and Welcome document too. Running `Scripts/generate-help-manual.py` refreshes those resources and both German manuals from the current catalog. The Swiss entries are derived resources: make wording corrections in the German review workflow so regeneration keeps them synchronized. Separate Swiss wording beyond these conventions would need its own review workflow.

## Braille

The bundled liblouis 3.39.0 tables are de-g0.utb (Basisschrift), de-g1.ctb (Vollschrift), and de-g2.ctb (Kurzschrift). The copy-tables.py helper follows their include dependencies when rebuilding the vendor package. German documents initially suggest Vollschrift. Existing English and Spanish choices remain available.

eBraille uses the registry values German grade0, German grade1, and German grade2. Regional German language tags retain their region, such as de-Brai-CH. Braille transcription follows the selected upstream table, independently of interface spelling.

Sources: [liblouis 3.39.0 tables](https://github.com/liblouis/liblouis/tree/v3.39.0/tables), [eBraille code registry](https://daisy.github.io/ebraille/published/registries/codes/), and [Apple string catalog documentation](https://developer.apple.com/documentation/Xcode/localizing-and-varying-text-with-a-string-catalog).

## Review package

The reviewer files live in outputs/ghostwriter-german-localization. Send the workbook, Read me, German Welcome and Help documents, braille checklist, and sample Markdown file. review.json is the matching source snapshot for importing the returned workbook; retain it with your copy. Reviewer files are outside the app resources.

To prepare review data:

```sh
python3 Scripts/german-localization-review.py prepare
```

Run Scripts/build-german-review.mjs with Node and the @oai/artifact-tool package available, passing the output directory. Its optional second argument is a directory for workbook previews. The workbook uses standard tables, row 2 headers, approval dropdowns, and no frozen panes or filter buttons.

Check a returned workbook first:

```sh
python3 Scripts/german-localization-review.py import returned-review.xlsx
```

Reading the returned workbook requires openpyxl. The importer validates the IDs, source version, drafts, review statuses, and format placeholders before writing. It rejects formulas and missing or duplicate rows. Approved and Changed entries are imported with --apply. Questions remain pending in Documentation/German translation review.json.

```sh
python3 Scripts/german-localization-review.py import returned-review.xlsx --apply
python3 Scripts/generate-help-manual.py
```

The review ledger preserves approved translations. prepare omits unchanged approved entries; --include-approved prepares a complete review copy. Keep each sent workbook with its matching review.json, and pass --manifest when importing an older package. Reconcile changes to source text before importing a stale workbook.

The Help screen and generated German manual share catalog translations. The Welcome document is reviewed by block. Existing Library copies remain user documents; new bundled-document installation uses the selected app language.

### Reviewed follow-up, 28 November 2026

The returned workbook in `outputs/ghostwriter-german-followup-simple-2026-11-27/ghostWriter-German-followup-reviewed.xlsx` contains 13 approved or changed rows. Eleven apply to current strings. Two approvals refer to retired translator-credit wording; the newer credits mentioning both German and Swiss German retain their existing review status.

`review-reconciled.json` in the same directory preserves the original nine-row handoff manifest separately and adds the four reviewer-supplied rows. It maps the old Deleted shortcut to Recently Deleted and the two older Help paragraphs to their current source entries. A `workbook_english` field records the earlier source text where needed, while the usual live-source and draft checks still validate the current target. Unknown rows are rejected. The optional compact-workbook column `German (Swiss spelling)` must match the generated Swiss text exactly; a mismatch stops the import for reconciliation.

The reviewed support wording, image/import Help, deletion terminology, and table-of-contents wording have been imported. Namen eingeben, Leeren, and Export were reconfirmed from the translator's email. Answered questions about obsolete text are recorded as Resolved, not as approvals of that obsolete text.

To reproduce the import against its pre-import baseline:

```sh
python3 Scripts/german-localization-review.py import outputs/ghostwriter-german-followup-simple-2026-11-27/ghostWriter-German-followup-reviewed.xlsx --manifest outputs/ghostwriter-german-followup-simple-2026-11-27/review-reconciled.json --apply
python3 Scripts/generate-help-manual.py
```

The importer deliberately rejects reapplying this snapshot after its drafts have changed. The regression tests reconstruct the baseline in temporary directories.

### Final email approval, 30 November 2026

Jonas approved the six final strings unchanged for German and Swiss German: the German/Swiss acknowledgments heading, both translator thank-you sentences, Rename Folder, Selected, and the image-attachment error. Their catalog review states and ledger entries now record that approval.

The two image-insertion commands reuse previously approved labels with an added ellipsis. Their review flags were reconciled without requesting another translation review. The combined copyright/version footer was administratively accepted by Marco, separately from Jonas's six-string approval. The obsolete deletion entry remains Resolved in the ledger and is not a pending translator question.

These updates change review metadata only. The 30 November 2026 archive, version 1.8.0 build 12, already contains the approved wording and does not need rebuilding for this approval. Distribution validation and device testing remain separate release checks.

## Validation

GermanBrailleTests checks all three real tables, ß and umlaut cells, BRF character encoding, eBraille language and grade metadata, regional German resources, and Swiss export footnote labels. The importer tests cover Swiss spelling, literal code examples, review states, and synchronization after import. Native-speaker review, braille-reader usability, and Excel navigation with VoiceOver require hands-on checks.
