# Spanish localization for iOS 1.13.0

The Spanish catalog, Welcome document and Help Manual are included in Debug and Release. The local StoreKit configuration contains Spanish names and descriptions for all four optional purchases. App Store Connect manages live product localization separately.

## Review history

The internal record in `Spanish translation review.json` tracks 938 catalog entries and 98 nonblank Welcome lines. Each record stores the English and Spanish text, source and review status. The 13 additional literal entries cover syntax, formatting and names.

- 560 entries came from the returned workbook and four from confirmed correspondence.
- 13 entries were approved by the project for use without external review.
- 458 project translations cover 353 interface entries, 104 Help entries and one Welcome line. These include 397 existing drafts and 61 new translations.
- One other Welcome line uses existing app wording that avoids a repeated “en” before “En este dispositivo”.

The last two groups account for 459 entries available for further language review. The November workbook contains an earlier selection of 379 items. Preserve its original snapshot when reconciling a late response. Compare both the English source and current Spanish before applying corrections.

## Terminology

The translators confirmed Ocultar for Dismiss, Edición for Editing, Redondeada for Rounded, ¡Aparición amistosa recibida! for Friendly Haunting Received and Apariciones amistosas for Friendly hauntings. The support explanation describes optional purchases that unlock no features. The credits use Jose María Ortiz and Mónica Montes.

Light is Medio for editor verbosity and Claro for appearance. The original follow-up decisions are in `Spanish translation follow-up.json`.

## Validation and future review

From the repository root, use Python with openpyxl installed.

```sh
python3 Scripts/validate-spanish-followup.py --check-app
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
