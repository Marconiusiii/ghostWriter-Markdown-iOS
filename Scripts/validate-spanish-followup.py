#!/usr/bin/env python3
"""Validate a simplified Spanish workbook, without importing or writing files."""
import argparse
from collections import Counter
import importlib.util
import json
from pathlib import Path
import re
import runpy
import openpyxl

ROOT = Path(__file__).resolve().parents[1]
DEFAULT = ROOT / 'outputs/ghostwriter-spanish-followup-simple-2026-11-28'
CURRENT = ROOT / 'outputs/ghostwriter-spanish-followup-1.13'
spec = importlib.util.spec_from_file_location('german_review', Path(__file__).with_name('german-localization-review.py'))
review = importlib.util.module_from_spec(spec)
spec.loader.exec_module(review)


def context_label(record):
    return record['item'] + ('\n' + record['context'] if record['context'] else '')


def validate_rows(records, sheets, headers):
    expected = {context_label(row): row for row in records}
    if len(expected) != len(records):
        raise ValueError('Duplicate manifest item labels.')
    if set(sheets) != {row['sheet'] for row in records}:
        raise ValueError('Unexpected or missing worksheets.')
    seen, counts = set(), Counter()
    for name, rows in sheets.items():
        if rows[1] != headers:
            raise ValueError(f'Unexpected columns in {name}.')
        for values in rows[2:]:
            if not any(value is not None and value != '' for value in values):
                continue
            if len(values) != 5:
                raise ValueError(f'Unexpected columns in {name}.')
            label, english, spanish, status, feedback = values
            if label not in expected or label in seen:
                raise ValueError(f'Duplicate or unknown item: {label}')
            record = expected[label]
            if record['sheet'] != name or record['english'] != english:
                raise ValueError(f'English source or worksheet changed: {record["item"]}')
            if status not in ('Needs review', 'Approved', 'Changed', 'Question'):
                raise ValueError(f'Unknown status: {record["item"]}')
            if not isinstance(spanish, str) or not spanish.strip():
                raise ValueError(f'Empty Spanish: {record["item"]}')
            if review.placeholder_arguments(record['key']) != review.placeholder_arguments(spanish):
                raise ValueError(f'Placeholder mismatch: {record["item"]}')
            # Bare schemes in Help may be followed by a sentence-ending period.
            for pattern in (r'https?://(?:[^\s)]*[^\s).,;:!?])?', r'\[\^[^\]]+\]', r'\{\{[^}]+\}\}', r'</?u>'):
                if Counter(re.findall(pattern, english)) != Counter(re.findall(pattern, spanish)):
                    raise ValueError(f'Protected syntax changed: {record["item"]}')
            if '"tactile"' in english and '"tactile"' not in spanish:
                raise ValueError(f'Tactile image marker changed: {record["item"]}')
            # Generated labels concatenate identifiers after their final space.
            if english.endswith(' ') and not spanish.endswith(' '):
                raise ValueError(f'Required final space missing: {record["item"]}')
            if 'Markdown Reference example:' in record['context']:
                pattern = r'^(\s*(?:#{1,6} |[-*] (?:\[[ xX]\] )?|\d+\. |>+ ))'
                marker = re.match(pattern, english)
                if marker and not spanish.startswith(marker[1]):
                    raise ValueError(f'Markdown prefix changed: {record["item"]}')
            seen.add(label)
            counts[status] += 1
    if seen != set(expected):
        raise ValueError('Workbook is missing review items.')
    return counts


def check_app():
    prepare = runpy.run_path(str(Path(__file__).with_name('prepare-spanish-followup.py')))
    manifest = prepare['snapshot']()
    ledger = json.loads(prepare['REVIEW'].read_text())
    catalog = json.loads((ROOT / 'ghostWriter/Localizable.xcstrings').read_text())['strings']
    records = manifest['records'] + manifest['approved']
    keys = [row['key'] for row in records + manifest['literal'] if row['kind'] == 'catalog']
    if Counter(keys + manifest['retired']) != Counter(key for key in catalog if key):
        raise ValueError('Missing or duplicate catalog entries.')
    for key in keys:
        unit = catalog[key].get('localizations', {}).get('es', {}).get('stringUnit', {})
        if unit.get('state') != 'translated' or not unit.get('value'):
            raise ValueError(f'Missing Spanish translation: {key}')
    sheets = {}
    for index, row in enumerate(records):
        key = row['kind'] + ':' + row['key']
        saved = ledger.pop(key, {})
        if any(saved.get(field) != row[field] for field in ('english', 'spanish')):
            raise ValueError(f'Reconcile review history for {key}')
        row.setdefault('sheet', 'Approved')
        row.setdefault('context', '')
        row.setdefault('item', f'Approved {index}')
        sheet = sheets.setdefault(row['sheet'], [[], manifest['headers']])
        sheet.append([context_label(row), row['english'], row['spanish'], row.get('status', 'Approved'), ''])
    if ledger:
        raise ValueError(f'Retired review record: {next(iter(ledger))}')
    counts = validate_rows(records, sheets, manifest['headers'])
    print(f'Validated {len(records)} Spanish entries. Review status: {dict(counts)}.')


def validate(workbook_path, manifest_path):
    manifest = json.loads(manifest_path.read_text())
    book = openpyxl.load_workbook(workbook_path, read_only=True, data_only=False)
    sheets = {}
    try:
        for sheet in book:
            rows = []
            for cells in sheet:
                if any(cell.data_type == 'f' for cell in cells):
                    raise ValueError(f'Formula found in {sheet.title}.')
                rows.append([cell.value for cell in cells])
            sheets[sheet.title] = rows
    finally:
        book.close()
    counts = validate_rows(manifest['records'], sheets, manifest['headers'])
    catalog = json.loads((ROOT / 'ghostWriter/Localizable.xcstrings').read_text())['strings']
    welcome = [(ROOT / 'ghostWriter' / directory / 'Welcome to ghostWriter Markdown.md').read_text().splitlines()
               for directory in ('Resources', 'es.lproj')]
    for record in manifest['records']:
        if record['kind'] == 'welcome':
            index = int(record['key'])
            if (not 0 <= index < min(map(len, welcome)) or welcome[0][index] != record['english']
                    or welcome[1][index] != record['current_spanish']):
                raise ValueError(f'Welcome changed since handoff: {record["item"]}')
            continue
        if record['kind'] == 'catalog':
            live = catalog.get(record['key'])
            if live is None:
                raise ValueError(f'Source removed since handoff: {record["item"]}')
            english = live.get('localizations', {}).get('en', {}).get('stringUnit', {}).get('value', record['key'])
            spanish = live.get('localizations', {}).get('es', {}).get('stringUnit', {}).get('value', '')
            if english != record['english'] or spanish != record['current_spanish']:
                raise ValueError(f'App source or translation changed since handoff: {record["item"]}')
    print(f'Validated {len(manifest["records"])} entries: {dict(counts)}. No files changed.')
    return counts


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check-app', action='store_true', help='Check current Spanish app resources without a workbook.')
    parser.add_argument('workbook', type=Path, nargs='?', default=CURRENT / 'ghostWriter-Spanish-followup.xlsx')
    parser.add_argument('--manifest', type=Path, default=CURRENT / 'review.json')
    args = parser.parse_args()
    try:
        if args.check_app:
            check_app()
        else:
            validate(args.workbook, args.manifest)
    except (ValueError, KeyError) as error:
        parser.exit(1, str(error) + '\n')
