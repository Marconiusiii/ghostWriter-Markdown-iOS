# Dutch localization

Use standard Dutch as written in the Netherlands, with "je" and "jij". The app uses the language code nl. Jaap Wortel is credited under Nederlandse vertaling. The first workbook contains draft translations for review. The review ledger starts empty.

## Sending the workbook

Send only [ghostWriter-Dutch-review.xlsx](../outputs/ghostwriter-dutch-localization/ghostWriter-Dutch-review.xlsx). Keep the matching review.json in the same folder. Archive both before preparing another handoff.

The sheets are Interface, Help and Welkom. Each sheet has instructions in A1 and one Excel table starting in row 2. Leave the context, English source and Dutch draft in columns A through C intact. Choose a status in column E.

- Te beoordelen leaves a row for later.
- Goedgekeurd accepts the Dutch draft.
- Gewijzigd uses the complete corrected Dutch text from column D.
- Vraag leaves a question in column F for discussion.

The reviewer only needs the workbook. He can return the edited .xlsx under a new name. Preserve placeholders, spacing, Markdown, JSON field names, links and technical examples. The importer identifies a row by its sheet, context, English and Dutch text. It tolerates reordered rows.

## Checking a returned workbook

From the project root, use Python 3 with openpyxl for read-only workbook inspection. Substitute the actual returned filename.

```sh
python3 -B Scripts/dutch-localization-review.py import returned.xlsx
```

The check compares each row with the original snapshot and live source, including placeholder types and positions. It rejects formulas, unknown or repeated rows, missing rows, unexpected statuses and incompatible corrections. Inspect the corrections and questions before applying. Use --manifest to select the matching review.json for another handoff.

```sh
python3 -B Scripts/dutch-localization-review.py import returned.xlsx --apply
```

Applying updates the Dutch catalog, corresponding StoreKit test translations and Welcome blocks, regenerates Help, and records decisions in Documentation/Dutch translation review.json. Help and the bundled manual share translated passages. The Dutch product names and description also need to be entered separately in App Store Connect for purchases. Keep existing product identifiers.

## Preparing a follow-up

Use a new output folder for each handoff. Run the builder with Node.js and @oai/artifact-tool available. The importer and builder use the same private snapshot. Only send the .xlsx file.

```sh
python3 -B Scripts/dutch-localization-review.py prepare --output outputs/ghostwriter-dutch-followup
node Scripts/build-dutch-review.mjs outputs/ghostwriter-dutch-followup
```

Unchanged approved rows drop out of subsequent workbooks. Pending items and questions stay in the review. Use --include-approved for a full copy. The review excludes stale catalog keys, superseded manual passages and standalone syntax examples without translatable text. When adding new dynamic strings, confirm that the source scan includes them.

## Dutch braille

The [liblouis 3.39.0 release](https://github.com/liblouis/liblouis/releases/tag/v3.39.0) supplies nl-NL-g0.utb for six-dot uncontracted Dutch. The table copy script includes its dependencies. BRF and eBraille suggest it for Dutch documents. The [eBraille code registry](https://daisy.github.io/ebraille/registries/codes/) lists Dutch grade1 for uncontracted Dutch. The language tag retains the document region when appropriate, for example nl-Brai-NL.

## Verification

Run the following check against the first handoff while the catalog still matches that snapshot. It exercises validation and applies sample corrections to a temporary project copy.

```sh
python3 -B Scripts/test-dutch-localization-review.py
```

The iOS test target includes DutchLocalizationTests and DutchBrailleTests for localized resources, folder counts, footnotes, six-dot translation, BRF output and eBraille metadata.
