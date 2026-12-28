#!/usr/bin/env python3
"""Prepare a pending-only Spanish review snapshot without changing app resources."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
REVIEW = ROOT / 'Documentation/Spanish translation review.json'
DEFAULT_OUTPUT = ROOT / 'outputs/ghostwriter-spanish-followup-1.13'
HEADERS = ['Item and context', 'English', 'Spanish', 'Status', 'Feedback']


def read_json(path):
    return json.loads(path.read_text())


def write_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')


def help_blocks():
    """Return translatable manual blocks with their heading path, excluding code."""
    text = (ROOT / 'ghostWriter/Resources/ghostWriter Help Manual.md').read_text().strip()
    blocks = re.findall(r"^\x60{3}[^\n]*\n.*?^\x60{3}$|^[^\n].*?(?=\n\n|\Z)", text, re.M | re.S)
    result, headings = {}, []
    for index, block in enumerate(blocks):
        if block.startswith("\x60\x60\x60html\n"):
            block = block[8:-4]
        elif block.startswith("\x60\x60\x60"):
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


def snapshot():
    review = read_json(REVIEW)
    catalog = read_json(ROOT / 'ghostWriter/Localizable.xcstrings')['strings']
    help_entries = help_blocks()
    sources = {p.stem: p.read_text() for p in (ROOT / 'ghostWriter').rglob('*.swift')}
    literal_keys = {'---', '```', '```swift', '| --- | --- |', '[home]: https://marconius.com',
                    '[Marconius](https://marconius.com)', '[Marconius][home]', '![](decorative-divider.png)',
                    'let note = "ghostWriter"', 'eBraille', 'PowerPoint', '%@: %@',
                    '`[image-1]: Chapter-1-images/mansion.jpg`'}
    pending, approved, literal, retired = [], [], [], []

    def record(kind, key, english, spanish, sheet, context, order):
        previous = review.get(kind + ':' + key, {})
        matches = previous.get('english') == english and previous.get('spanish') == spanish and spanish
        row = dict(kind=kind, key=key, english=english, spanish=spanish,
                   provenance=previous['source'] if matches else 'Current app text')
        if matches and previous['status'] == 'Approved':
            approved.append(row)
        else:
            pending.append(dict(row, current_spanish=spanish, context=context, sheet=sheet, order=order))

    for key, entry in catalog.items():
        if not key:
            continue
        loc = entry.get('localizations', {})
        english = loc.get('en', {}).get('stringUnit', {}).get('value', key)
        current = loc.get('es', {}).get('stringUnit', {}).get('value', '')
        if key in literal_keys:
            literal.append(dict(kind='catalog', key=key, value=current or english, reason='Literal syntax or name'))
            continue
        topic = help_entries.get(key)
        files = [name for name, source in sources.items() if json.dumps(key, ensure_ascii=False) in source]
        # Manual Help entries can survive a rewrite. Keep interpolated and StoreKit strings.
        state = entry.get('extractionState')
        if not topic and not files and (state == 'stale' or (
                state == 'manual' and '%' not in key and key != 'Help keep ghostWriter writing and haunting.')):
            retired.append(key)
            continue
        context = topic['context'] if topic else interface_context(key, {'area': ' '.join(files)}, entry.get('comment', ''))
        record('catalog', key, english, current, 'Help' if topic else 'Interface', context, topic['order'] if topic else 0)

    welcome_source = (ROOT / 'ghostWriter/Resources/Welcome to ghostWriter Markdown.md').read_text().splitlines()
    welcome_spanish = (ROOT / 'ghostWriter/es.lproj/Welcome to ghostWriter Markdown.md').read_text().splitlines()
    if len(welcome_source) != len(welcome_spanish):
        raise ValueError('Reconcile the English and Spanish Welcome lines before preparing a review.')
    for index, english in enumerate(welcome_source):
        if english.strip():
            record('welcome', str(index), english, welcome_spanish[index], 'Welcome', 'Welcome document', index)
    pending.sort(key=lambda r: (['Interface', 'Help', 'Welcome'].index(r['sheet']), r['order'], r['english'].casefold()))
    for sheet in ('Interface', 'Help', 'Welcome'):
        for number, row in enumerate((r for r in pending if r['sheet'] == sheet), 1):
            row['item'] = f'{sheet} {number}'
            row['status'] = 'Needs review'
    manifest = dict(version=1, headers=HEADERS, source_hashes={
        'catalog': hashlib.sha256((ROOT / 'ghostWriter/Localizable.xcstrings').read_bytes()).hexdigest(),
        'welcome': hashlib.sha256((ROOT / 'ghostWriter/Resources/Welcome to ghostWriter Markdown.md').read_bytes()).hexdigest(),
        'help': hashlib.sha256((ROOT / 'ghostWriter/Resources/ghostWriter Help Manual.md').read_bytes()).hexdigest(),
        'review': hashlib.sha256(REVIEW.read_bytes()).hexdigest()},
        records=pending, approved=approved, literal=literal, retired=retired)
    return manifest


def prepare(output):
    manifest = snapshot()
    pending = manifest['records']
    output.mkdir(parents=True, exist_ok=True)
    write_json(output / 'review.json', manifest)
    print(json.dumps(dict(pending=Counter(r['sheet'] for r in pending), approved=len(manifest['approved']),
                          literal=len(manifest['literal']), retired=len(manifest['retired']),
                          missing_drafts=sum(not r['spanish'] for r in pending)), ensure_ascii=False))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=DEFAULT_OUTPUT)
    prepare(parser.parse_args().output)
