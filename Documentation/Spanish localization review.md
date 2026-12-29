# Spanish localization for iOS

The Spanish catalog, Welcome document and Help Manual are included in Debug and Release. The local StoreKit configuration contains Spanish names and descriptions for all four optional purchases. App Store Connect manages live product localization separately.

## Review history

The internal record in `Spanish translation review.json` tracks 938 catalog entries and 98 nonblank Welcome lines. Each record stores the English and Spanish text, source and review status. The 13 additional literal entries cover syntax, formatting and names.

Version 1.13.0 shipped with 577 approved entries and 459 entries awaiting independent review. The November follow-up workbook came back after release with 372 approvals and seven corrections.

## Follow-up for the next update

The returned workbook was matched against the original November snapshot by item, context and English source. The 379 rows break down as follows.

- 333 approvals match the app after restoring required spacing in five rows.
- Three corrections were adopted verbatim.
- Four corrections were adapted to preserve JSON values and keep PowerPoint terminology consistent.
- Twelve approved drafts had already been revised in the app. The current wording was retained apart from the keyboard terminology update.
- 27 entries were superseded or retired.

Four previously approved passages also received terminology updates. Their earlier translations remain in the review record. The current totals are 909 approved entries and 127 available for review, covering 87 interface entries, 38 Help passages and two Welcome lines.

The original snapshot is in `outputs/ghostwriter-spanish-followup-simple-2026-11-28`. The returned workbook is `outputs/ghostWriter-Spanish-followup.xlsx`. Preserve the original files and use the follow-up item identifiers in the review record to trace decisions.

## Terminology

The translators confirmed Ocultar for Dismiss, Edición for Editing, Redondeada for Rounded, ¡Aparición amistosa recibida! for Friendly Haunting Received and Apariciones amistosas for Friendly hauntings. The support explanation describes optional purchases that unlock no features. The credits use Jose María Ortiz and Mónica Montes.

Light is Medio for editor verbosity and Claro for appearance. The original follow-up decisions are in `Spanish translation follow-up.json`.

Use Intro for the Return key, Volver a for footnote return links and Notas del presentador for PowerPoint speaker notes. Keep the literal Word stylesheet values `left`, `center`, `right` and, where supported, `justify` alongside their Spanish explanations.

## Validation and future review

From the repository root, use Python with openpyxl installed.

```sh
python3 Scripts/validate-spanish-followup.py --check-app
python3 Scripts/test-spanish-followup.py
```

This checks the current catalog and Welcome text against the internal record, including format arguments and protected syntax. Generate the bundled Help Manual with `Scripts/generate-help-manual.py` after Help changes. Check both built configurations for the Spanish strings and documents.

For a future handoff, generate a fresh snapshot in a new folder. Keep the snapshot with its workbook until the review is reconciled.

```sh
folder=outputs/ghostwriter-spanish-followup-1.13
python3 Scripts/prepare-spanish-followup.py --output "$folder"
node Scripts/build-spanish-followup.mjs "$folder"
python3 Scripts/validate-spanish-followup.py "$folder/ghostWriter-Spanish-followup.xlsx" --manifest "$folder/review.json"
```

The workbook builder requires @oai/artifact-tool. Send only the validated workbook. Validate returned workbooks with the same manifest. Reconcile corrections and questions before updating the catalog and review record.

## Device checks

Check Spanish control names, actions, status counts, Help, restored documents and export options with VoiceOver on iPhone and iPad. Prioritize Spanish grade 1 braille for hands-on reading. Grade 2 still needs a full human review.
