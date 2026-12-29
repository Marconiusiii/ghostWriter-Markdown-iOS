#!/usr/bin/env python3
"""Check pending-only scope and safe review edits using the current snapshot."""
import copy
import importlib.util
import json
import re
import runpy
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('spanish_validator', Path(__file__).with_name('validate-spanish-followup.py'))
validator = importlib.util.module_from_spec(spec)
spec.loader.exec_module(validator)
prepare = runpy.run_path(str(Path(__file__).with_name('prepare-spanish-followup.py')))
MANIFEST = prepare['snapshot']()
CATALOG = {r['key']: r for r in MANIFEST['records'] + MANIFEST['approved'] if r['kind'] == 'catalog'}


class SpanishFollowupTests(unittest.TestCase):
    def setUp(self):
        # Exercise workbook edits even after the translators approve these examples.
        self.records = [dict(CATALOG[key], sheet='Interface', item=f'Interface {index}', context='File errors')
                        for index, key in enumerate(('Could not rename %@. %@', 'Could not read %@. %@'), 1)]
        self.headers = MANIFEST['headers']
        self.sheets = {'Interface': [[], self.headers] + [
            [validator.context_label(r), r['english'], r['spanish'], 'Needs review', ''] for r in self.records]}

    def test_sorting_and_direct_spanish_edits(self):
        self.sheets['Interface'][2:] = list(reversed(self.sheets['Interface'][2:]))
        for row in self.sheets['Interface'][2:]:
            row[2] += ' Detalles.'
            row[3] = 'Changed'
        self.assertEqual(validator.validate_rows(self.records, self.sheets, self.headers)['Changed'], 2)

    def test_rejects_missing_and_duplicate_rows(self):
        for rows in (self.sheets['Interface'][:-1], self.sheets['Interface'] + [self.sheets['Interface'][-1]]):
            with self.assertRaises(ValueError):
                validator.validate_rows(self.records, {'Interface': rows}, self.headers)

    def test_rejects_modified_source_or_context(self):
        for column in (0, 1):
            sheets = copy.deepcopy(self.sheets)
            sheets['Interface'][2][column] += ' changed'
            with self.assertRaises(ValueError):
                validator.validate_rows(self.records, sheets, self.headers)

    def test_rejects_placeholder_loss_or_type_change(self):
        for value in ('Sin marcadores.', '%lld: %@'):
            sheets = copy.deepcopy(self.sheets)
            sheets['Interface'][2][2] = value
            with self.assertRaisesRegex(ValueError, 'Placeholder mismatch'):
                validator.validate_rows(self.records, sheets, self.headers)

    def test_rejects_empty_spanish_and_unknown_status(self):
        for column, value in ((2, ''), (3, 'Done')):
            sheets = copy.deepcopy(self.sheets)
            sheets['Interface'][2][column] = value
            with self.assertRaises(ValueError):
                validator.validate_rows(self.records, sheets, self.headers)

    def test_catalog_coverage_has_no_gaps_or_overlaps(self):
        catalog = json.loads((ROOT / 'ghostWriter/Localizable.xcstrings').read_text())['strings']
        groups = [[r['key'] for r in MANIFEST[group] if r.get('kind', 'catalog') == 'catalog']
                  for group in ('records', 'approved', 'literal')]
        groups.append(MANIFEST['retired'])
        flattened = sum(groups, [])
        self.assertEqual(len(flattened), len(set(flattened)))
        self.assertEqual(set(flattened), set(catalog) - {''})

    def test_email_decisions_and_approved_welcome_not_repeated(self):
        pending = {r['key'] for r in MANIFEST['records']}
        self.assertTrue({'Dismiss', 'Editing', 'Rounded', 'Friendly Haunting Received'}.isdisjoint(pending))
        ledger = json.loads(prepare['REVIEW'].read_text())
        self.assertEqual({r['key'] for r in MANIFEST['records'] if r['kind'] == 'welcome'},
                         {key.removeprefix('welcome:') for key, row in ledger.items()
                          if key.startswith('welcome:') and row['status'] != 'Approved'})
        self.assertTrue(all(r['spanish'].strip() for r in MANIFEST['records']))
        self.assertEqual({r['status'] for r in MANIFEST['records']}, {'Needs review'})

    def test_light_preserves_the_reviewed_verbosity_context(self):
        pending = {r['key']: r for r in MANIFEST['records']}
        approved = {r['key']: r for r in MANIFEST['approved'] if r['kind'] == 'catalog'}
        self.assertNotIn('editorVerbosity.light', pending)
        self.assertEqual(approved['editorVerbosity.light']['spanish'], 'Medio')
        self.assertNotIn('Light', pending)
        self.assertEqual(approved['Light']['spanish'], 'Claro')

    def test_followup_keeps_required_spacing(self):
        for key in ('  * Nested bullet', 'Footnote ', 'Footnote %lld: ', 'Quote: ', 'Return to '):
            row = CATALOG[key]
            self.assertEqual(row['provenance'], 'Spanish follow-up workbook')
            self.assertEqual(re.findall(r'^ +| +$', row['spanish']), re.findall(r'^ +| +$', key))

    def test_keyboard_and_speaker_note_terms(self):
        self.assertEqual(CATALOG['Speaker notes']['spanish'], 'Notas del presentador')
        for row in CATALOG.values():
            if 'speaker notes' in row['english'].lower():
                self.assertIn('notas del presentador', row['spanish'].lower())
                self.assertNotIn('notas del orador', row['spanish'].lower())
            if re.search(r'\bpress(?:ing|ed)? Return\b', row['english'], re.I):
                self.assertIn('Intro', row['spanish'])
                self.assertNotIn('Retorno', row['spanish'])
        self.assertEqual(CATALOG['Return to ']['spanish'], 'Volver a ')
        manual = (ROOT / 'ghostWriter/es.lproj/ghostWriter Help Manual.md').read_text()
        self.assertIn('Pulsa Intro dos veces', manual)
        self.assertNotIn('Retorno', manual)
        self.assertNotIn('notas del orador', manual.lower())

    def test_word_alignment_errors_preserve_json_values(self):
        for choices in ('left, center, or right', 'left, center, right, or justify'):
            text = CATALOG[f'%@.alignment must be {choices}.']['spanish']
            self.assertIn('%@.alignment', text)
            pattern = r'\b(?:left|center|right|justify)\b'
            self.assertEqual(re.findall(pattern, text), re.findall(pattern, choices))


if __name__ == '__main__':
    unittest.main()
