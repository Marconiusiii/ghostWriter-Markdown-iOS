# ghostWriter Help Manual

You can read this manual in the Library or open it from the ghostWriter Help Manual button in Help. Your Library copy is editable, so you can try a Markdown example right here or add a note of your own.

When you choose Back after editing, choose Save to keep your changes, Don’t Save to discard them, or Cancel to keep reading and editing. You can also save as you go with File Actions > Save Now.

## Markdown and writing

### Getting started with Markdown

Markdown lets you format a document as you write in plain text. You can type a heading or a list using a few punctuation marks, then choose Render to read the formatted result.

Press Return twice to start a new paragraph. The blank line tells Markdown where one paragraph ends and the next begins.

For a heading, type a number sign and a space before the words, as in # Meeting notes. Within that section, you could use ## Decisions and ## Next steps. Each additional number sign takes you one level deeper, up to Heading 6.

Put two asterisks on each side of a word for bold, or one on each side for italic. To start a list, type a hyphen and a space for bullets or 1. and a space for numbered items.

You can also choose formatting from Insert. For examples you can copy into your document, open File Actions > Markdown Reference.

### Creating and opening documents

Choose New in the Library to create a document in your current folder. To return to something you’ve written, select its name in the Library.

Choose New Folder to create a folder in your current location. When you create a folder, you can choose how you’d like to name the documents you create there. Enter the folder name, then choose an option under “New documents.”

“Use app setting” follows your choice under “When Starting a New Document” in Settings.

“Ask for a name” lets you enter a name each time you create a document in this folder.

“Use today’s date” names each new document in this folder with the current date.

You can change this at any time. Open the folder’s actions and choose “New document settings.”

To bring in an existing file, open the folder where you’d like to keep it and choose Import. You can select Markdown, plain text, Word, or PowerPoint files. Word and PowerPoint files become Markdown documents. If a filename is already in use, the imported copy gets a number.

When you import one file, ghostWriter opens it in the editor. If an import message appears, dismiss it to start editing. When you import several files, choose the one you want to open from the Library.

Imported Markdown, text, and Word files can be up to 128 MiB. For larger documents, split the content into smaller files before importing.

In Help, choose Restore Helper Files, then Restore to add fresh copies of the Help and Welcome files to your Library in the current app language. If a filename is already in use, the new copy gets a number.

### Writing and editing

You can use Insert as you write or select words you’ve already written and apply formatting to them. For example, to link the words “meeting agenda” to a website, select those words and choose Insert > Link. They’ll be filled in as the link text. Enter the web address as the destination.

To organize information into a table, choose Table in Insert and enter the number of columns and rows. Count the header row as your first row. For a schedule with a header and three appointments, enter four rows.

Open File Actions when you want to save, share, find and replace text, or look up Markdown syntax. Opening File Actions dismisses the keyboard. Choose Cancel to close the sheet.

If someone gives you a line number to review, choose File Actions > Jump to Line. Enter the number and choose Jump to place the cursor on that line.

### Lists and indentation

When Automatic Lists is enabled, pressing Return after a bullet, numbered item, or task continues that list. Press Return on an empty list item to end the list.

Use Indent and Outdent above the on-screen keyboard to change the nesting level of the current line or selected lines. Choose tabs, two spaces, or four spaces in Settings > Editing.

### Outline and formatted preview

Outline lists the headings you’ve written, in document order, along with their levels. If you’re taking meeting notes and want to add a decision, choose Outline, then your Decisions heading. The cursor moves there so you can continue writing.

Choose Render when you’d like to read the formatted document. You can navigate its headings, read a table, or follow a footnote and return to the sentence it came from.

### HTML and CSS in your document

Write HTML alongside Markdown, then choose Render to review it. You can use headings, paragraphs, emphasis, links, images, lists, tables, subscript, superscript, and details disclosures. Put HTML examples inside backticks or a fenced code block to display the code instead.

Add a style block to write CSS, or use a style attribute on an HTML element:

```html
<style>
h2 { color: navy; }
</style>

<h2>My heading</h2>
<p style="font-style: italic;">A styled paragraph.</p>
```

In File Actions, choose Base Style. Standard supplies a neutral stylesheet, ghostWriter supplies the app's document theme, and None starts with browser defaults. Authored CSS applies after the selected stylesheet, following normal CSS precedence. Save the choice, then choose Render to review it. This choice also sets the initial style for HTML export.

Style blocks do not appear as document text or headings. A Markdown level-one heading or an HTML h1 supplies the document's visible title; when neither exists, the document name supplies it. Outline includes authored HTML headings.

Use <details> with a <summary> to create an expandable section. The summary names the section; the remaining content appears when you expand it in Render.

Scripts, event handlers, embedded pages, and form controls are not supported in rendered documents. Use native document HTML for structure and CSS for presentation.

### Images and descriptions

Choose Insert, then Image from Files or Image from Photo Library to attach a picture. Enter alternative text describing what the image communicates, or mark it decorative if it adds no information. The image is stored with the document and referenced in its Markdown.

When you attach an image or import pictures from Word or PowerPoint, ghostWriter saves them in a folder beside your Markdown file. For example, the pictures for Garden.md go in Garden-images. If you move or copy the document in Files, keep the image folder beside it and leave the folder name unchanged.

In a Word or PowerPoint import, you might see `![Red rose][image-1]` where a picture belongs. The first pair of brackets contains the image description. The second points to a matching line at the end of the document, such as `[image-1]: Garden-images/rose.jpg`. This relative path tells ghostWriter to look in Garden-images for rose.jpg, starting from the folder that contains Garden.md.

Image from Web inserts a link to an image at an http:// or https:// address. Rendering may contact that website to load the image, and the image remains dependent on its availability.

Choose Tactile Graphic for an SVG, PNG, or JPG prepared for tactile presentation. Supply a description so readers can understand its purpose.

Attached images can be up to 10 MiB and 40 megapixels each. Reduce larger images before inserting them.

### Footnotes

A footnote gives you a place for a source or a side comment while keeping the sentence easy to follow. Place the cursor where you want the reference, choose Insert > Footnote, enter the note, and choose Insert. The first note adds a Footnotes heading at the end of your document. You can rename that heading and edit the definitions beneath it. Your cursor stays just after the reference so you can keep writing.

You can also type a footnote yourself. For example, add [^map] after a walking direction. On a separate line, type [^map]: Route checked against the city trail map. The label connects the direction to its source. For a longer note, indent each continuation line by four spaces or a tab.

In Render, HTML, and EPUB, follow a reference to its entry in the numbered list of notes. If the first note is cited twice, its references are 1a and 1b. To resume at the second reference, choose the return arrow labeled 1b. Its link name is “Return to 1b.” PDF collects notes at the end of each source document. Word places editable footnotes on the page containing the first reference. When combining documents, each document’s labels refer to its own notes.

## Library and storage

### Saving and storage

ghostWriter saves your writing after you pause typing and when the app enters the background. Choose File Actions > Save Now for an immediate save. The Help Manual prompts you to save edits when you leave.

Choose Settings > Files > Document Storage to select on-device or iCloud storage. Open the ghostWriter folder in Files to access your Markdown files. Use Import to copy documents from another Files provider.

### Finding and organizing documents

If you remember a phrase from a document, enter it in Library Search. Search checks both the filenames and the text inside your documents.

Use Sort to choose Sort By and Sort Order. The Library and each folder remember their own sorting choices. Last Opened sorts by when documents were most recently opened in the editor.

Choose Manual sorting to arrange items yourself. With Search cleared and at least two items available, choose Edit, move items with the reorder controls, then choose Done Editing. Folders and unpinned documents can be arranged together.

Pin keeps documents at the beginning of the document group. In Manual order, pinned documents can be reordered within their own group.

Touch and hold a file or folder to open its actions, or use its VoiceOver Actions. These include renaming, moving, and deleting; files also offer actions such as duplication and sharing.

Delete moves an item to Deleted. Restore returns it to its previous folder if that folder still exists, or to Documents otherwise. Deleting and restoring a folder keeps its contents together. Permanent deletion cannot be undone.

### File word count

Choose Word Count in a file’s actions to count its words, sentences, and characters. Characters include Markdown punctuation, spaces, and line breaks. You can count any individual file, including one excluded from compilations.

### Folder statistics

To check the length of several documents together, choose Total Word Count in their folder’s actions. The total includes Markdown files in nested folders and follows your saved compilation choices. The result shows words, sentences, characters, and the number of documents counted.

Choose Cancel to stop counting. Partial total lists any files the app could not read.

### Touch gestures

Swipe left on a document for Share and Delete or right for Pin or Unpin. Retry Download appears after a failed download.

Swipe left on a folder for Move and Delete or right for Rename. Touch and hold an item for its full actions menu.

## Accessibility and Settings

### VoiceOver

In Settings > VoiceOver Settings, choose Editor Verbosity. Light announces list changes, indentation, and Insert actions. Full also announces completed Markdown structures. Choose Off to silence these editing announcements.

Use File List Verbosity to choose Creation Dates, Modified Dates, and Compilation Status for Library rows. Compilation Status shows a circled checkmark or minus and reports Included in Compilations or Excluded from Compilations.

Turn on Heading Swipe Navigation to move between headings in the editor. With the three-finger gestures available, swipe right for the next heading or left for the previous heading. Braille Screen Input uses its own gestures.

Open VoiceOver Actions on a file, folder, or open folder’s heading for its commands.

### Keyboard shortcuts

Enable Keyboard Shortcuts under Editing in Settings to use the app’s hardware keyboard commands.

In the Library, Command-N creates a document, Command-Shift-I imports files, and Command-comma opens Settings.

In the editor, use Command-S for Save Now, Command-Shift-F for Find and Replace, Command-R for Render, Command-Shift-O for Outline, Command-Shift-I for Insert, Command-Shift-J for Jump to Line, and Command-W to close the editor.

Press Escape to dismiss the editor keyboard.

### Settings

Choose where you’d like to begin under When App Opens. You can start in the Library, create a new document, or pick up where you left off in your last document. When Starting a New Document sets the default naming choice.

Under Editing, choose Indentation, Automatic Lists, and Keyboard Shortcuts. Under Appearance, choose Theme and Editor Font.

Enable Status Bar and choose Customize Status Bar to select the information below the editor. Turn on Sentences to show the sentence count. Enable Render Sound to play a sound when rendering.

Under Export, choose Use smart punctuation and Thematic separator. Choose Set eBraille Defaults for metadata to reuse in new exports.

## Sharing and compilations

### Sharing a document

In the editor, choose File Actions > Share, then an export format. When the output is ready, choose an app or Save to Files from the Share Sheet. Library file actions also offer sharing.

Choose Markdown to continue editing the source, Plain Text for text without Markdown marks, HTML for a web document, Word Document for a Word file, or PDF for fixed pages. EPUB is a reflowable ebook, PowerPoint is a presentation, and eBraille and Braille Ready Format provide braille output.

To combine several documents into one output, use Export Compilation… on their folder.

### Compilation Export

A compilation brings several documents together in one file. For example, you can keep a separate file for each meeting and share the month’s notes as one PDF. Choose Export Compilation… in the folder’s context menu or VoiceOver Actions. Inside an open folder, you can use its heading actions. Enter a name for the exported file and choose a format.

Use the switches in Files and folders to select what to include. Expand a folder to choose individual items inside it. Turn off a folder to leave out everything inside it for this export. If you turn it back on, your individual selections are restored.

The initial order comes from saved Manual order, regardless of the Library’s current sort or pinned documents. Choose Edit to rearrange files and folders, then Done Editing to return to selection. Moving a folder moves its contents together. These changes apply only to this export.

To save an inclusion preference for future exports, use Exclude from Compilations or Include in Compilations in a file or folder’s Library actions, an open folder’s heading actions, or the editor’s File Actions. These saved exclusions also apply to folder word, sentence, and character totals. Exporting a folder directly always uses that folder as the scope, even if it is excluded from compilations of its parent.

Each document uses its first top-level Heading 1 as its title. Any introductory text stays before that heading. A document without a top-level Heading 1 uses its filename as its title. Footnote labels belong to the document where you wrote them, so two files can both use [^source] for different notes.

Word and PDF offer Start each document on a new page. Turn it off to let the documents flow together. In Word, an empty paragraph separates documents, as if you pressed Return twice between them.

Preserve individual document heading structure keeps each document’s heading levels. Turn it off to keep only the first document’s title at Heading 1 and move the remaining headings down one level. Heading 6 stays at Heading 6, so original Heading 5 and Heading 6 headings can end up at the same level. This option is available for Word, PDF, HTML, Markdown, EPUB, and eBraille.

Choose the options for your format, then Export and share…. Preparation progress identifies the current document and how many documents have been prepared, including any needed iCloud downloads. The app then creates the output and opens the Share Sheet. Cancel stops the export. If a document or linked file cannot be read, the app reports an error.

If the output arrives as a ZIP, extract it before opening the document and keep the extracted files together so linked images and attachments remain available. Format-specific topics explain Word styles, presentation structure, ebook output, and braille settings.

### Smart punctuation in exports

Turn on Settings > Export > Use smart punctuation to convert straight quotes and apostrophes to curly marks and three periods to an ellipsis (…). It applies to individual and compilation exports in every format.

Code, link destinations, and image paths are left unchanged. Existing curly punctuation and ellipses are kept. Dashes and runs of four or more periods are not converted. For braille output, punctuation is converted before translation.

Review the result before publication. The conversion uses surrounding text to interpret punctuation and can mistake unusual quotations, leading apostrophes, abbreviations, or measurement marks. Review multilingual text for quotation style and spacing.

For Markdown export, enabling this option can also change the spelling and spacing of Markdown syntax. Leave it off when you need an unchanged copy of a single document’s Markdown.

### Text, PDF, and ebook formats

Markdown retains editable Markdown syntax. A compilation combines the sources into normalized Markdown, which can change syntax and spacing. If assets are included in a ZIP, extract it and keep the files together.

Plain Text removes Markdown syntax while retaining readable structure. Level 1 and 2 headings are underlined, deeper headings state their level, lists keep bullets and numbers, and tables become aligned columns.

Settings > Export > Thematic separator replaces Markdown thematic breaks with your chosen decoration in Plain Text and Word exports. None omits them. Plain Text centers the characters with spaces within 72 columns; their appearance depends on the font and app used to read the file.

When exporting HTML or PDF, turn on Table of Contents before choosing Export and share…. The toggle is off by default and is also available for compilations. The contents uses all nonempty heading levels in their final exported order, omits the opening title, and is omitted if no entries remain. HTML places a collapsed Table of Contents disclosure after the opening title. Activate its summary to show or hide the nested heading links. PDF adds linked entries with final page numbers and begins the remaining content on a new page after the contents. A following Heading 2 is an ordinary contents entry in these formats.

HTML preserves document structure, embeds supported attached images, and retains image descriptions. In the HTML style picker, choose None to omit the app stylesheet, Standard for a simple theme, or ghostWriter for the app theme. The ghostWriter style follows the reader's light or dark appearance. Standard and ghostWriter include their styles in the exported file and work offline. Text size follows the app used to open it.

In HTML output, choose Complete document for a standalone web page or Content only to paste into an existing page. Content only omits the document wrapper and app stylesheet. Authored style blocks and inline styles are retained. Both Copy HTML Source and Export and share… use this choice. Web image links remain linked to their original URLs. Heading links work with or without a Table of Contents.

Complete HTML exports place authored style blocks in the head, after any selected app stylesheet. Choosing None preserves your CSS while omitting the app stylesheet. EPUB also retains supported HTML and authored CSS; its appearance depends on the reading app. In compilations, authored styles apply to the combined document.

Choose Copy HTML Source to copy the selected HTML output as plain text, including its tags, with your selected style and Table of Contents options. Paste it into a code editor or an HTML source field. Choose Export and share… to save or share the HTML file. Copying includes embedded images, but does not copy separate linked attachments; use the exported files when you need those attachments.

PDF produces tagged, fixed pages with headings, lists, tables, and image descriptions. Pages use US Letter with one-inch margins. Headings stay with the following text, and table rows stay together.

When using VoiceOver on macOS with a one-page PDF, activating a footnote link or its return link may leave the reading cursor on the source link or move it near the target. Navigation to the exact note or reference is unreliable.

EPUB produces a reflowable ebook with heading navigation and active links. For braille publications, see Braille exports.

Word, PDF, PowerPoint, plain text, and braille exports use document structure rather than CSS layout. They preserve supported headings, paragraphs, emphasis, links, lists, tables, and image descriptions. Details disclosures become ordinary sections: the summary becomes a heading and all enclosed content is included, even when the disclosure is collapsed in Render. Nested disclosures become deeper subsections, up to heading level six. CSS colors, positioning, and other visual rules are not translated into these formats.

## Word and PowerPoint

### Importing Word documents

Choose Import in the Library and select a .docx file. Headings, lists, tables, quotations, code, links, and footnotes convert to Markdown. Bold, italic, strikethrough, and underline carry over. Underline uses the <u> tag.

Your imported copy keeps footnote references in the text and collects their definitions at the end. Tracked changes read as they would with the edits accepted.

Attached images are saved alongside the Markdown file with their descriptions. If an image needs a description, the import result identifies it so you can add one.

Linked images in Word files must be inside the same folder as the Word file or one of its subfolders. Place those images there before importing, or embed them in the Word document.

### Word Export

To export your open document, choose File Actions > Share > Word Document. To combine documents, choose Export Compilation… on a folder and select Word Document. When the file is ready, share it or choose Save to Files.

You can continue working with the structure you set up in Markdown. Use Word’s heading navigation to move between sections, edit list items, or add rows to a table. The first row contains your column headings. Links and text formatting carry over, and quotes and code blocks have their own paragraph styles.

Task items begin with Completed or Not completed. Markdown footnotes become editable Word footnotes. Repeated references point to the same note.

Settings > Export > Thematic separator chooses a centered decoration for Markdown thematic breaks such as --- on their own line. None omits the separator. The same choice applies to Plain Text and to compilations unless the selected Word stylesheet specifies thematicBreak.

Choose Word Stylesheet in the exporter to apply a named JSON stylesheet.

### Word Stylesheet

A Word stylesheet lets you reuse formatting across documents. For example, you could give a set of handouts larger type and wider line spacing. When exporting a document or compilation, choose Large Print, Standard Word output, or your own stylesheet in the Word Stylesheet picker. Your choice carries over to the next Word export.

To add your own stylesheet, first open the Word export options. In Files, open the Word Stylesheets folder in your active ghostWriter storage location and place your JSON file there. Give it a name you’ll recognize in the picker. You can also use an existing word-theme.json file.

The exporter checks the files and explains invalid or unavailable choices. Correct the reported problem or choose Standard Word output. A selected file is read again at export time so changes apply to the next export.

Optional title and subtitle definitions format only an opening Heading 1 immediately followed by Heading 2, allowing blank lines. Both definitions must be present. When the pair qualifies, its Heading 1 supplies the title even if the filename is different. Any intervening content, a missing definition, or a missing heading leaves both headings with standard formatting. They remain Word Heading 1 and Heading 2 for structure and heading navigation.

In compilations, only the first source document can supply the opening title and subtitle pair. Preserve individual document heading structure must be on. Use headings from the source text for the pair.

A stylesheet can override the global thematic separator for Word, add paragraph indentation and pagination, and supply headers, footers, and page numbers. Plain Text continues using the global thematic separator. Fonts are not embedded, so Word may substitute an unavailable font.

#### Word Stylesheet reference

Every style sheet must contain version with the number 1. Optional top-level fields are body, headings, quote, code, list, table, page, title, subtitle, thematicBreak, header, footer, differentFirstPage, paragraphAfterHeading, metadata, and tableOfContents. Use the exact field names and capitalization. The headings object accepts keys 1 through 6, written in quotes, to style the resulting Word heading levels after any compilation heading changes.

The body, each heading, quote, code, list, and table objects accept font, size, color, bold, italic, spaceBefore, spaceAfter, lineSpacing, and alignment. Font is a name such as Georgia or Arial, with 1 to 128 characters and no control characters. Size is 1 to 200 points and is rounded to the nearest half point. Color is six hexadecimal digits without #, such as 203864. Bold and italic are true or false, without quotes.

SpaceBefore and spaceAfter set paragraph spacing from 0 to 720 points. Use the JSON spellings spaceBefore and spaceAfter, starting with a lowercase s. LineSpacing is a multiplier from 0.5 to 5, such as 1.5 for one-and-a-half spacing; its JSON spelling is lineSpacing. Alignment is left, center, right, or justify, in quotes. Spacing and alignment in code apply to code-block paragraphs; inline code uses only the font, size, color, bold, and italic settings.

The page object accepts width, height, top, right, bottom, and left, all in points. There are 72 points in an inch. Width and height must each be 144 to 1584 points. Margins must each be 0 to 720 points and must leave at least 72 points of content width and height. Without page settings, Word output uses US Letter, 612 by 792 points, with 72-point margins. Paragraph and page measurements are rounded to the nearest twentieth of a point.

Body settings are inherited by paragraph styles unless a more specific style supplies its own setting. Standard heading sizes, bold headings, and monospaced code remain unless overridden in their respective objects. List settings style list text and paragraphs; numbering, starting numbers, and nesting still follow the source. Table settings style table text and paragraphs; table borders and header-row structure retain the standard output.

Keep the JSON file at or below 64 KiB. Include only the settings you want to change. Unknown fields, unsupported versions, incorrect value types, and out-of-range values prevent Word export and produce an error. Correct the named setting in word-theme.json and export again, or choose Standard Word output. JSON requires double quotes around field names and text values; comments and trailing commas are not allowed.

tableOfContents enables a Word table of contents when present; omit it to leave contents out. Its optional fields are title (1 to 128 characters on one line; default Table of Contents, localized to the app language), minimumLevel (default 1), maximumLevel (default 3), pageNumbers (default true), and pageBreakAfter (default true). Heading levels must be from 1 to 6, with minimumLevel no greater than maximumLevel. The contents follows the opening title and any recognized subtitle, excluding both from its entries. An ordinary Heading 2 remains an entry when title/subtitle styles are not both defined. Compilations use their final exported heading levels.

The table of contents includes links. In Word, update the entire table after opening or editing the document to calculate its page numbers.

widowControl asks Word to keep at least two paragraph lines together at the top and bottom of a page. keepLinesTogether asks Word to keep a paragraph on one page when it fits. These differ from keepWithNext, which keeps a paragraph with the next paragraph. Set them on body or on a specific paragraph style. Word determines pagination using the fonts and page settings available when the document is opened.

paragraphAfterHeading contains headingLevels, a nonempty array of distinct numbers from 1 to 6, and firstLineIndent, a number from 0 to 720 points. For example, set headingLevels to [1, 2] and firstLineIndent to 0 to remove indentation from the first body paragraph after Heading 1 or Heading 2 while body.firstLineIndent supplies the normal indent. Blank paragraphs are ignored. A new heading replaces the previous heading; a list, table, quote, code block, image, or thematic break ends the rule. The rule applies to body paragraphs within the same source document. Heading levels are the resulting Word levels after compilation heading changes.

For placeholders, give header or footer a template instead of text and pageNumber. A template accepts up to 1024 characters on one line, with placeholders {{title}}, {{subtitle}}, {{author}}, {{heading1}}, {{heading2}}, {{pageNumber}}, and {{date}}. Names are case-sensitive. Unknown placeholders and unmatched double braces are errors. Existing text remains literal and never expands placeholders.

metadata accepts optional title, subtitle, and author strings, each at most 1024 characters on one line. The title placeholder uses metadata.title or the export title when omitted. Subtitle and author use the corresponding metadata values, or empty text when omitted. Metadata supplies export information without inserting a title page or changing Markdown. It is separate from the title and subtitle paragraph styles. Missing values leave surrounding template punctuation in place. The date placeholder is the export date in UTC, written as YYYY-MM-DD.

The pageNumber placeholder creates a Word PAGE field. heading1 and heading2 create Word STYLEREF fields that use the exported Heading 1 and Heading 2 styles. In Word print layout, these look for the first matching heading on the page, then preceding pages, then following pages. A heading level absent from the document produces empty text. Word evaluates these fields as it lays out the document; other readers or previews may show cached values. Update fields in Word before final printing or sharing. Optional title and subtitle formatting retains heading structure and therefore still participates in heading fields.

Paragraph styles accept firstLineIndent in points from 0 to 720, plus true or false for pageBreakBefore, pageBreakAfter, keepWithNext, widowControl, and keepLinesTogether. Omit a property to inherit its value. Page break after inserts a page break after the paragraph. The table object does not accept pageBreakBefore or pageBreakAfter; page breaks are not inserted inside table cells. Heading styles can use keepWithNext to stay with the following paragraph.

Optional title and subtitle objects accept the same properties as other paragraph styles. Define both to enable opening-pair formatting. The default example and Large Print stylesheet omit both.

thematicBreak accepts behavior set to separator, omit, or pageBreak. For separator, supply text containing 1 to 128 characters on one line. Omit text for the other behaviors. If thematicBreak is absent, the global thematic separator applies.

header and footer each accept text, pageNumber, and alignment. Text is literal text of at most 1024 characters on one line. pageNumber is true or false and appends an automatic Word page number after the text. Include any wanted space in the text, such as Page followed by a space. Alignment is left, center, or right; the default is left.

Set differentFirstPage to true to leave the first page's header and footer blank. Headers, footers, and page numbering apply to the whole exported document, including compilations. Header and footer distances are 18 points from the page edge; leave sufficient page margins for their text. Use heading placeholders for running chapter headings.

Default stylesheet example:

```json
{
  "version": 1,
  "body": { "font": "Georgia", "size": 12, "color": "202020", "spaceAfter": 8, "lineSpacing": 1.15 },
  "headings": {
    "1": { "font": "Arial", "size": 24, "color": "203864", "bold": true, "spaceBefore": 12, "spaceAfter": 8 },
    "2": { "font": "Arial", "size": 18, "color": "203864", "spaceBefore": 10, "spaceAfter": 6 },
    "3": { "size": 15 },
    "4": { "size": 13 },
    "5": { "size": 12 },
    "6": { "size": 12, "italic": true }
  },
  "quote": { "italic": true, "spaceBefore": 6, "spaceAfter": 6 },
  "code": { "font": "Courier New", "size": 10, "alignment": "left" },
  "list": { "spaceAfter": 4 },
  "table": { "font": "Arial", "size": 11 },
  "page": { "width": 612, "height": 792, "top": 72, "right": 72, "bottom": 72, "left": 72 }
}
```

### PowerPoint import

To turn a slide deck into notes you can edit, choose Import and select the .pptx file. Choose the content you want, then Import as Markdown. You can select several presentations at once. Each becomes a separate document in the current folder.

Select slide text, tables, images, speaker notes, formatting, and links as needed. Additional choices include hidden slides, decorative images, slide numbers, dates, and headers and footers. For speaker notes with slide titles, select Speaker notes and turn off Slide text, Tables, and Images.

A title slide supplies Heading 1. Other slide titles become Heading 2. Untitled slides use their original slide number. Speaker notes follow three asterisks on their own line.

Lists keep their nesting. Merged tables become labeled rows. Images retain available descriptions. Review object order in slides with multiple columns.

Use an unlocked .pptx file up to 512 MiB, with up to 500 slides and 4,096 internal entries.

### PowerPoint export

PowerPoint creates a widescreen .pptx presentation. A level 1 heading before the first slide titles the presentation. Content before the first level 2 heading appears on the title slide. Each level 2 heading begins and titles a new slide. Deeper headings and paragraphs become slide text. Put three asterisks on a line by themselves to begin speaker notes, which continue until the next level 2 heading.

PowerPoint keeps bulleted and numbered lists, including nested levels. Task lists become list items beginning with Completed or Not completed. Links remain clickable, including links inside table cells. Quotes become paragraphs introduced by Quote, and code blocks become monospaced text without syntax highlighting.

PowerPoint tables become editable tables with a header row. Column alignment, supported text formatting, and links are retained. Tables use the selected theme, and text wraps inside cells. Tables and surrounding text stay in Markdown order. Images referenced inside cells appear as separate slide pictures. Tables in speaker notes remain labeled text rows.

PowerPoint includes attached images from Files or the Photo Library and PNG, JPEG, or SVG images linked with HTTPS addresses. Images retain their alternative text. SVG images become high-resolution PNG pictures, preserving their colors and transparency. Unavailable, invalid, or oversized images are skipped while the rest of the presentation exports.

PowerPoint allows up to four included images per slide. If a slide contains too much text, too many images, or a table that is too wide or tall, divide the content with another level 2 heading.

Choose Presentation theme and Font family to set the presentation’s appearance. These choices are remembered for future exports. Themes affect slide backgrounds, text, and links; image colors are unchanged.

## Braille exports

### Braille exports

Choose eBraille for a reflowable braille publication with heading navigation and active links, or Braille Ready Format for fixed-layout braille. The output filenames end in .ebrl and .brf respectively.

For eBraille, select a braille code and enter the author, producer, copyright date, and whether the export contains the complete document. Enter the date as a year, year and month, or full date, such as 2026, 2026-04, or 2026-04-17.

Additional eBraille details include source work, publisher, rights, subject, description, and education level.

Braille Ready Format creates fixed-layout braille with a .brf filename. Choose Braille display or Emboss on paper. Common page uses 40 cells by 25 lines. Select Custom braille page to choose another number of cells and lines. Lists use braille bullets, tables become labeled rows, tasks state Completed or Not completed, and images become labeled descriptions.

For embossed pages, Include braille page numbers places each number at the bottom right and reserves the final line. Turn it off to use every selected line for document content. Set paper size, physical margins, binding margins, and single-sided or interpoint output in the embossing software.

Braille Ready Format writes a link label followed by its address in parentheses. A link whose label is already the address appears once. Internal document links include the link text without the fragment address. eBraille and EPUB retain active links.

Choose Unified English Braille, US English braille (EBAE), or Spanish braille in grade 1 or grade 2, or German grade 0 (Basisschrift), grade 1 (Vollschrift), or grade 2 (Kurzschrift). German grade 0 is uncontracted, grade 1 is partially contracted, and grade 2 is contracted. German documents initially suggest grade 1. Code blocks keep their line breaks and spacing and use uncontracted braille.

The app remembers your braille grade, producer name, and last Braille Ready Format layout. A compilation uses one selected braille code for the entire output, including documents whose source languages differ. Page numbering continues across the combined BRF output.
