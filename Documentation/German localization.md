# German localization

German interface and Help translations use standard German spelling with ß and informal "du". Drafts are available in the app for review. Translator approval is recorded separately from compilation and automated testing.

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

## Validation

GermanBrailleTests checks all three real tables, ß and umlaut cells, BRF character encoding, eBraille language and grade metadata, and German resource fallback for de-CH. Native-speaker review, braille-reader usability, and Excel navigation with VoiceOver require hands-on checks.
