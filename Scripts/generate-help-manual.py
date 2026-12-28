#!/usr/bin/env python3
"""Build the bundled Markdown manual from the same content as native Help."""
from pathlib import Path
import subprocess
import json
import tempfile
from swiss_german import sync_resources

root = Path(__file__).resolve().parents[1]
view = (root / 'ghostWriter/Views/HelpView.swift').read_text()
model = view[view.index('struct HelpTopic:'):]
source = 'import Foundation\n' + model
for path in ['ghostWriter/Word/WordExportHelpContent.swift', 'ghostWriter/Export/CompilationHelp.swift']:
    source += '\n' + (root / path).read_text()
source += r'''
var manual = "# ghostWriter Help Manual\n\n"
manual += "You can read this manual in the Library or open it from the ghostWriter Help Manual button in Help. Your Library copy is editable, so you can try a Markdown example right here or add a note of your own.\n\nWhen you choose Back after editing, choose Save to keep your changes, Don’t Save to discard them, or Cancel to keep reading and editing. You can also save as you go with File Actions > Save Now.\n\n"
func appendTopic(_ topic: HelpTopic, level: Int) {
    manual += String(repeating: "#", count: level) + " " + topic.title + "\n\n"
    for paragraph in topic.paragraphs {
        if paragraph.hasPrefix("<style>") {
            manual += "```html\n" + paragraph + "\n```\n\n"
        } else {
            manual += paragraph + "\n\n"
        }
    }
    if topic.offersStylesheetCopy {
        manual += "Default stylesheet example:\n\n```json\n" + WordExportHelp.example + "\n```\n\n"
    }
    for child in topic.subtopics { appendTopic(child, level: level + 1) }
}
for category in HelpCategory.all {
    manual += "## " + category.title + "\n\n"
    for topic in category.topics { appendTopic(topic, level: 3) }
}
let word = "# Word export\n\n" + WordExportHelp.workflow.joined(separator: "\n\n")
    + "\n\n## Named stylesheets\n\n" + WordExportHelp.theme.joined(separator: "\n\n")
    + "\n\n## JSON specification\n\n" + WordExportHelp.reference.joined(separator: "\n\n")
    + "\n\n### Additional paragraph and document settings\n\n" + WordExportHelp.advanced.joined(separator: "\n\n")
    + "\n\n## Default stylesheet example\n\n```json\n" + WordExportHelp.example + "\n```\n"
let output = ["manual": manual.trimmingCharacters(in: .whitespacesAndNewlines) + "\n", "word": word]
let encoded = try JSONEncoder().encode(output)
print(String(decoding: encoded, as: UTF8.self))
'''
with tempfile.TemporaryDirectory(prefix='ghostwriter-manual-') as temporary:
    swift = Path(temporary) / 'main.swift'
    swift.write_text(source)
    output = json.loads(subprocess.check_output(['swift', '-module-cache-path', str(Path(temporary) / 'cache'), str(swift)], text=True))
for path in ['Documentation/Help.md', 'ghostWriter/Resources/ghostWriter Help Manual.md']:
    (root / path).write_text(output['manual'])
(root / 'Documentation/Word export.md').write_text(output['word'])

# Localized manuals use the same source and catalog entries as native Help.
import re
sync_resources(root)
catalog = json.loads((root / 'ghostWriter/Localizable.xcstrings').read_text())['strings']
for language in ('de', 'de-CH', 'nl', 'es'):
    localized = []
    # Keep fenced examples together even when they contain blank lines.
    blocks = re.findall(r'^```[^\n]*\n.*?^```$|^[^\n].*?(?=\n\n|\Z)', output['manual'].strip(), re.M | re.S)
    for block in blocks:
        if block.startswith('```'):
            fence, _, example = block.partition('\n')
            if fence != '```html':
                localized.append(block)
                continue
            prefix, key, suffix = fence + '\n', example.removesuffix('\n```'), '\n```'
        else:
            match = re.match(r'^(#+ )?(.*)$', block, re.S)
            prefix, key, suffix = match.group(1) or '', match.group(2), ''
        unit = catalog.get(key, {}).get('localizations', {}).get(language, {}).get('stringUnit')
        if not unit:
            raise ValueError(f'Missing {language} Help translation: ' + key)
        localized.append(prefix + unit['value'] + suffix)
    folder = root / f'ghostWriter/{language}.lproj'
    folder.mkdir(exist_ok=True)
    (folder / 'ghostWriter Help Manual.md').write_text('\n\n'.join(localized) + '\n')
