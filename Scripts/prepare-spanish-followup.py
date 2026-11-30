#!/usr/bin/env python3
"""Prepare a pending-only Spanish review snapshot without changing app resources."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import openpyxl

ROOT = Path(__file__).resolve().parents[1]
RETURNED = ROOT / 'outputs/ghostwriter-spanish-localization/ghostWriter-Spanish-review-1.xlsx'
LATER = ROOT / 'outputs/01a09650-5057-7ed1-bbbb-44ed78b13463/spanish-2026-09-20/ghostWriter-Spanish-review.xlsx'
DEFAULT_OUTPUT = ROOT / 'outputs/ghostwriter-spanish-followup-simple-2026-11-28'
HEADERS = ['Item and context', 'English', 'Spanish', 'Status', 'Feedback']


def read_json(path):
    return json.loads(path.read_text())


def write_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')


def workbook_rows(path):
    book = openpyxl.load_workbook(path, read_only=True, data_only=False)
    result, welcome = {}, []
    for sheet in book:
        rows = list(sheet.values)[2:]
        if sheet.title in ('Interface', 'Accessibility', 'Help and onboarding', 'Exports'):
            for row in rows:
                if not row[0]:
                    continue
                identifier, area, usage, english, draft, correction, status, notes, *_ = row
                result[english] = dict(id=identifier, context=usage or '', area=area or '',
                    spanish=correction or draft or '', status=status, notes=notes or '')
        elif sheet.title == 'Welcome document':
            welcome = [dict(id=r[0], kind=r[1], english=r[2] or '', spanish=r[4] or r[3] or '',
                            status=r[5], notes=r[6] or '') for r in rows if r[0]]
    book.close()
    return result, welcome


def help_blocks():
    """Return translatable manual blocks with their heading path, excluding code."""
    blocks = (ROOT / 'ghostWriter/Resources/ghostWriter Help Manual.md').read_text().strip().split('\n\n')
    result, headings = {}, []
    in_code = False
    for index, block in enumerate(blocks):
        if block.startswith('```') or in_code:
            if block.count('```') % 2:
                in_code = not in_code
            continue
        match = re.match(r'^(#+) (.*)$', block, re.S)
        if match:
            level, key = len(match[1]), match[2]
            headings = headings[:level - 1] + [key]
            context = 'Help heading: ' + ' > '.join(headings[1:] or headings)
        else:
            key = block
            context = 'Help: ' + ' > '.join(headings[1:] or headings)
        result.setdefault(key, dict(context=context, order=index))
    return result


def interface_context(key, historical, comment):
    specific = {
        'Ask for a name': 'New-document naming option: ask for a filename each time.',
        'Use': 'BRF export: purpose of the output, such as a braille display or embossed pages.',
        'None': 'Export separator style: omit the thematic separator.',
        'Standard': 'HTML export style: plain presentation, as opposed to the ghostWriter style.',
        'Midnight': 'PowerPoint presentation theme: dark colors.',
        'Warm paper': 'PowerPoint presentation theme: warm paper colors.',
        'High contrast light': 'PowerPoint presentation theme: high contrast on a light background.',
        'High contrast dark': 'PowerPoint presentation theme: high contrast on a dark background.',
        'Layout': 'BRF export page layout.',
        'Location': 'Location of the Word Stylesheets folder in document storage.',
        'Description': 'Description field used for publication metadata or an inserted image.',
        'Title': 'eBraille export: document title.',
        'Subject': 'eBraille publication metadata: subject or topic.',
        'Rights': 'eBraille publication metadata: rights statement.',
        'Produced by': 'Person or organization producing the braille edition.',
        'Publisher': 'Person or organization publishing the eBraille edition.',
        'Complete document': 'eBraille setting: whether the export contains the complete work.',
        'Complete transcription': 'eBraille metadata: a complete transcription of the work.',
        'Footnote ': 'Exported footnote label. A reference identifier is appended; keep the final space.',
        'Return to ': 'Footnote return-link name. A reference such as 1b is appended; keep the final space.',
        'Footnote %lld: ': 'Exported footnote label; %lld is the note number. Keep the final space.',
        'Completed:': 'Prefix before a completed task in an exported document.',
        'Not completed:': 'Prefix before an incomplete task in an exported document.',
        'Quote: ': 'Prefix before a quotation in a PowerPoint export. Keep the final space.',
        'Code (%@):': 'Exported code label; %@ is the programming language.',
        'Recently Deleted, %@': 'Library shortcut announcement; %@ is a localized item count.',
        'Could not rename %@. %@': 'Folder rename failure: first %@ is the folder name; second is the error detail.',
        'New exports will use %@.': 'Confirmation after choosing a default braille code; %@ is the code name.',
        'Preparing %@…': 'Export progress; %@ is the document name.',
        'The file will record this as %@.': 'eBraille date preview; %@ is the normalized date stored in the export.',
        'None selected': 'Attachment picker: no file or photo has been selected.',
        'Large Print': 'Built-in Word stylesheet with larger type.',
        'Folder Name': 'Folder-name input label.',
        'Folder name': 'Folder-name input label in the rename dialog.',
        'New documents': 'Folder setting for naming newly created documents.',
        'New document settings': 'Folder action for changing its document-naming preference.',
        'Use app setting': 'Folder naming option: inherit the default in Settings.',
        'Use today’s date': 'Folder naming option: use the current date for each new filename.',
        'Thank you to Jose María Ortiz and Mónica Montes for helping with the Spanish translation.': 'Acknowledgment sentence. Both names are already confirmed; review the surrounding wording only.',
        'ghostWriter has no ads or subscriptions. If it helps you write, you can support future updates with one of these optional friendly hauntings. Every option offers the same heartfelt thank-you.': 'Optional support purchases. Apariciones amistosas is already agreed. Review the full explanation, including that purchases unlock no features.',
        '© %@ Marco Salsiccia, Version %@ (%@)': 'About footer: placeholders are year, version, and build. Keep the name unchanged.',
    }
    if key in specific:
        return specific[key]
    if key in ('word', 'words', 'character', 'characters', 'sentence', 'sentences', 'line', 'lines',
               'selected word', 'selected words', 'selected character', 'selected characters'):
        return 'Editor status: word following a count. Preserve singular or plural.'
    if re.search(r'\b(?:must|Omit|Unknown setting|Unmatched|Unclosed|Unsupported placeholder)\b', key) and any(
            token in key for token in ('.', 'stylesheet', 'placeholder', 'version')):
        if any(token in key for token in ('alignment', '.font', '.color', '.text', '.template', 'page.', 'metadata.',
                'thematicBreak', 'tableOfContents', 'paragraphAfterHeading', 'version', 'null', 'placeholder', '%@.%@', 'setting:')):
            return 'Word stylesheet validation. Keep JSON field names, values, and placeholders unchanged.'
    if key.startswith(('  *', '*', '_', '# ', '## ', '### ', '- [', '1. ', '2. ', '>', '`', '<u>', '| ', '~', '![', 'A sentence with a note.')):
        return 'Markdown Reference example: translate the prose and preserve the Markdown syntax.'
    area = historical.get('area', '')
    categories = [('PowerPointTheme', 'PowerPoint presentation theme'), ('PowerPoint', 'PowerPoint import or export'),
        ('WordStylesheet', 'Word stylesheet selection'), ('ThematicSeparator', 'Export separator style'),
        ('Compilation', 'Compilation export'), ('EBrailleMetadataSettings', 'Default eBraille metadata in Settings'),
        ('EBraille', 'eBraille export'), ('BRF', 'Braille Ready Format export'),
        ('BrailleTranslator', 'Braille code selection'), ('Liblouis', 'Braille translation error'),
        ('DocumentLanguage', 'Document language metadata'), ('ShareSheet', 'Export sharing'),
        ('EPUB', 'EPUB export'), ('PDF', 'PDF export')]
    for token, label in categories:
        if token in area:
            return label + '.'
    for candidate in (comment, historical.get('context', '')):
        if candidate and '.swift' not in candidate and candidate not in ('Visible interface', 'App text', 'New entry. Review the current app text.'):
            return candidate.replace('Spanish wording awaits translator review.', '').replace('New label awaiting translator review.', '').strip()
    return ''


def prepare(output):
    old, old_welcome = workbook_rows(RETURNED)
    later, later_welcome = workbook_rows(LATER)
    decisions = read_json(ROOT / 'Documentation/Spanish translation follow-up.json')
    for english, decision in decisions['translations'].items():
        old[english] = dict(spanish=decision['value'], status='Approved' if decision['reviewed'] else 'Needs review',
                            notes='', context='', area='')
    # Reuse exact approved Welcome prose and headings in other resources too.
    # Markdown heading markers are presentation, not new translation work.
    for row in old_welcome:
        if row['status'] in ('Approved', 'Changed') and row['english'].strip():
            english = re.sub(r'^#{1,6} ', '', row['english'])
            spanish = re.sub(r'^#{1,6} ', '', row['spanish'])
            old.setdefault(english, dict(spanish=spanish, status='Approved', notes='', context='Welcome document', area=''))
    catalog = read_json(ROOT / 'ghostWriter/Localizable.xcstrings')['strings']
    help_entries = help_blocks()
    swift = '\n'.join(p.read_text() for p in (ROOT / 'ghostWriter').rglob('*.swift'))
    # Literal source usage rescues active entries which Xcode marked stale.
    def active(key, entry):
        return entry.get('extractionState') != 'stale' or key in help_entries or json.dumps(key, ensure_ascii=False) in swift
    literal_keys = {'---', '```', '```swift', '| --- | --- |', '[home]: https://marconius.com',
                    '[Marconius](https://marconius.com)', '[Marconius][home]', '![](decorative-divider.png)',
                    'let note = "ghostWriter"', 'eBraille', 'PowerPoint'}
    overrides_path = output / 'drafts.json'
    overrides = read_json(overrides_path) if overrides_path.exists() else {}
    pending, approved, literal, retired = [], [], [], []
    for key, entry in catalog.items():
        if not key:
            continue
        if not active(key, entry):
            retired.append(key)
            continue
        english = entry.get('localizations', {}).get('en', {}).get('stringUnit', {}).get('value', key)
        unit = entry.get('localizations', {}).get('es', {}).get('stringUnit', {})
        current = unit.get('value', '')
        # Catalog keys can differ from their displayed English (positional
        # placeholders, or a context-specific key). Match the actual handoff key.
        reviewed = old.get(key, {})
        historical = later.get(key, {})
        if key == 'editorVerbosity.light':
            # The returned workbook explicitly approved Medio for verbosity.
            reviewed = old['Light']
        elif key == 'Light':
            # That approval never covered the separate light appearance theme.
            reviewed = {}
        if key in literal_keys:
            literal.append(dict(key=key, value=current or english, reason='Literal Markdown syntax, URL, or proper name'))
            continue
        if reviewed.get('status') in ('Approved', 'Changed') and (not current or current == reviewed['spanish']):
            approved.append(dict(kind='catalog', key=key, english=english, spanish=reviewed['spanish'],
                                 provenance='returned workbook or confirmed email'))
            continue
        draft = current or historical.get('spanish') or reviewed.get('spanish') or ''
        context = help_entries[key]['context'] if key in help_entries else interface_context(key, historical or reviewed, entry.get('comment', ''))
        record = dict(kind='catalog', key=key, english=english, spanish=draft,
                      current_spanish=current, context=context,
                      sheet='Help' if key in help_entries else 'Interface',
                      order=help_entries.get(key, {}).get('order', 0),
                      provenance='current catalog' if current else 'earlier workbook draft' if draft else 'new draft required')
        record.update(overrides.get(key, {}))
        pending.append(record)
    old_by_text = {r['english']: r for r in old_welcome if r['english']}
    later_by_text = {r['english']: r for r in later_welcome if r['english']}
    welcome_source = (ROOT / 'ghostWriter/Resources/Welcome to ghostWriter Markdown.md').read_text().splitlines()
    welcome_spanish = (ROOT / 'ghostWriter/es.lproj/Welcome to ghostWriter Markdown.md').read_text().splitlines()
    # The installed Spanish document may still correspond to an earlier source.
    # Use text identity in reviewed workbooks, never line number alone, as approval.
    for index, english in enumerate(welcome_source):
        if not english.strip():
            continue
        previous = old_by_text.get(english, {})
        if previous.get('status') in ('Approved', 'Changed'):
            approved.append(dict(kind='welcome', key=str(index), english=english, spanish=previous['spanish'],
                                 provenance='returned workbook'))
            continue
        if english.startswith('```') or english in ('---', 'let appName = "ghostWriter Markdown"', 'print(appName)') or re.fullmatch(r'\|(?:\s*---\s*\|)+', english):
            literal.append(dict(kind='welcome', key=str(index), value=english, reason='Literal Markdown or code'))
            continue
        draft = later_by_text.get(english, {}).get('spanish', '')
        row = dict(kind='welcome', key=str(index), english=english, spanish=draft, current_spanish='',
                   context='Welcome document', sheet='Welcome', order=index,
                   provenance='earlier workbook draft' if draft else 'new draft required')
        row.update(overrides.get('welcome:' + str(index), {}))
        pending.append(row)
    pending.sort(key=lambda r: (['Interface', 'Help', 'Welcome'].index(r['sheet']), r['order'], r['english'].casefold()))
    for sheet in ('Interface', 'Help', 'Welcome'):
        for number, row in enumerate((r for r in pending if r['sheet'] == sheet), 1):
            row['item'] = f'{sheet} {number}'
            row['status'] = 'Needs review'
    manifest = dict(version=1, headers=HEADERS, source_hashes={
        'catalog': hashlib.sha256((ROOT / 'ghostWriter/Localizable.xcstrings').read_bytes()).hexdigest(),
        'welcome': hashlib.sha256((ROOT / 'ghostWriter/Resources/Welcome to ghostWriter Markdown.md').read_bytes()).hexdigest(),
        'help': hashlib.sha256((ROOT / 'ghostWriter/Resources/ghostWriter Help Manual.md').read_bytes()).hexdigest(),
        'returned_workbook': hashlib.sha256(RETURNED.read_bytes()).hexdigest()},
        records=pending, approved=approved, literal=literal, retired=retired)
    output.mkdir(parents=True, exist_ok=True)
    write_json(output / 'review.json', manifest)
    print(json.dumps(dict(pending=Counter(r['sheet'] for r in pending), approved=len(approved), literal=len(literal),
                          retired=len(retired), missing_drafts=sum(not r['spanish'] for r in pending)), ensure_ascii=False))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=DEFAULT_OUTPUT)
    prepare(parser.parse_args().output)
