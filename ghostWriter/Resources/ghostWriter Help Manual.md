# ghostWriter Help Manual

Open ghostWriter Help Manual from the Library or the ghostWriter Help Manual button in Help. After editing, choose Back, then Save to keep your edits, Don’t Save to discard them, or Cancel to continue editing. To save while reading, choose File Actions > Save Now.

## Markdown and writing

### Getting started with Markdown

Leave a blank line between paragraphs. Begin a heading with a number sign and a space, such as # Chapter one. Add another number sign for each deeper level, up to six.

Use **two asterisks** for bold or *one asterisk* for italic. Begin a list item with a hyphen and a space or a number followed by a period and a space.

Open File Actions > Markdown Reference for examples you can copy.

### Creating and opening documents

Choose New in the Library to create a document in the current folder. Select a document to open it.

Choose New Folder, enter its name, and set New documents to Use app setting, Ask for a name, or Use today’s date. To change it later, open the folder’s actions and choose New document settings. Each folder has its own choice. Use app setting follows When Starting a New Document in Settings.

Choose Import to copy files into the current folder. Word and PowerPoint files become Markdown documents. A numbered filename distinguishes copies with the same name.

### Writing and editing

Open File Actions for saving, sharing, Find and Replace, Jump to Line, and Markdown Reference. File Actions dismisses the keyboard. Choose Cancel to close the sheet.

Choose Insert to add formatting at the cursor or apply it to selected text. For Link, enter the link text and its destination. For Table, enter the column count and row count, including the header row.

To move to a line, choose File Actions > Jump to Line, enter its number, and choose Jump.

### Footnotes

Place the cursor after the text you want to annotate. Choose Insert > Footnote, enter the note, and choose Insert. Continue writing after the reference or edit the definition at the end of the document.

To type a note, write a reference such as [^source] in the text. On a separate line, write [^source]: followed by the note. Use the same label to refer to the note again. Indent continuation lines by four spaces or a tab.

Render and HTML provide a link to each note and a return link for each reference. Word exports editable footnotes. Compilations match each reference to its definition in the same source document.

### Lists and indentation

When Automatic Lists is enabled, pressing Return after a bullet, numbered item, or task continues that list. Press Return on an empty list item to end the list.

Use Indent and Outdent above the on-screen keyboard to change the nesting level of the current line or selected lines. Choose tabs, two spaces, or four spaces in Settings > Editing.

### Outline and formatted preview

Choose Outline, then a heading to move the cursor to that section.

Choose Render to read the formatted document.

### Images and descriptions

Choose Insert, then Image from Files or Image from Photo Library to attach a picture. Enter alternative text describing what the image communicates, or mark it decorative if it adds no information. The image is stored with the document and referenced in its Markdown.

Image from Web inserts a link to an image at an http:// or https:// address. Rendering may contact that website to load the image, and the image remains dependent on its availability.

Choose Tactile Graphic for an SVG, PNG, or JPG prepared for tactile presentation. Supply a description so readers can understand its purpose.

## Library and storage

### Saving and storage

ghostWriter saves your writing after you pause typing and when the app enters the background. Choose File Actions > Save Now for an immediate save. The Help Manual prompts you to save edits when you leave.

Choose Settings > Files > Document Storage to select on-device or iCloud storage. Open the ghostWriter folder in Files to access your Markdown files. Use Import to copy documents from another Files provider.

### Finding and organizing documents

Search in the Library checks document names and contents.

Use Sort to choose Sort By and Sort Order. The Library and each folder remember their own sorting choices. Last Opened sorts by when documents were most recently opened in the editor.

Choose Manual sorting to arrange items yourself. With Search cleared and at least two items available, choose Edit, move items with the reorder controls, then choose Done Editing. Folders and unpinned documents can be arranged together.

Pin keeps documents at the beginning of the document group. In Manual order, pinned documents can be reordered within their own group.

Touch and hold a file or folder to open its actions, or use its VoiceOver Actions. These include renaming, moving, and deleting; files also offer actions such as duplication and sharing.

Delete moves an item to Deleted. Restore returns it to its previous folder if that folder still exists, or to Documents otherwise. Deleting and restoring a folder keeps its contents together. Permanent deletion cannot be undone.

### File word count

Choose Word Count in a file’s actions to count its words, sentences, and characters. Characters include Markdown punctuation, spaces, and line breaks. You can count any individual file, including one excluded from compilations.

### Folder statistics

Choose Total Word Count in a folder’s actions to count the included Markdown files in that folder and its subfolders. The result shows words, sentences, characters, and the number of documents counted.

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

In the Library, Command-N creates a document, Command-O imports files, and Command-comma opens Settings.

In the editor, use Command-S for Save Now, Command-F for Find and Replace, Command-R for Render, Command-Shift-O for Outline, Command-Shift-I for Insert, Command-J for Jump to Line, and Command-W to close the editor.

Press Escape to dismiss the editor keyboard.

### Settings

When App Opens selects the Library, a new document, or your last document. When Starting a New Document sets the default naming choice.

Under Editing, choose Indentation, Automatic Lists, and Keyboard Shortcuts. Under Appearance, choose Theme and Editor Font.

Enable Status Bar and choose Customize Status Bar to select the information below the editor. Turn on Sentences to show the sentence count. Enable Render Sound to play a sound when rendering.

Under Export, choose Use smart punctuation and Thematic separator. Choose Set eBraille Defaults for metadata to reuse in new exports.

## Sharing and compilations

### Sharing a document

In the editor, choose File Actions > Share, then an export format. When the output is ready, choose an app or Save to Files from the Share Sheet. Library file actions also offer sharing.

Choose Markdown to continue editing the source, Plain Text for text without Markdown marks, HTML for a web document, Word Document for a Word file, or PDF for fixed pages. EPUB is a reflowable ebook, PowerPoint is a presentation, and eBraille and Braille Ready Format provide braille output.

To combine several documents into one output, use Export Compilation… on their folder.

### Compilation Export

To combine a folder’s documents, choose Export Compilation… from its context menu or VoiceOver Actions. Inside an open folder, use its heading actions. Enter Document name and choose Export format.

Use the switches in Files and folders to select what to include. Expand a folder to choose individual items inside it. Turning off a folder excludes all of its contents; turning it back on restores the individual selections.

The initial order comes from saved Manual order, regardless of the Library’s current sort or pinned documents. Choose Edit to rearrange files and folders, then Done Editing to return to selection. Moving a folder moves its contents together. These changes apply only to this export.

To save an inclusion preference for future exports, use Exclude from Compilations or Include in Compilations in a file or folder’s Library actions, an open folder’s heading actions, or the editor’s File Actions. These saved exclusions also apply to folder word, sentence, and character totals. Exporting a folder directly always uses that folder as the scope, even if it is excluded from compilations of its parent.

Each document uses its opening Heading 1 as its title, or its filename if it has no opening Heading 1. Document name sets the output filename. Footnote labels belong to each source document, so separate chapters can reuse a label.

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

HTML preserves document structure, embeds supported attached images, and retains image descriptions. Choose Standard or ghostWriter with the HTML style picker when exporting a document or compilation. The ghostWriter style automatically follows the reader’s light or dark appearance. Its styling is included in the exported file and works offline. Text size follows the app used to open it.

PDF produces tagged, fixed pages with headings, lists, tables, and image descriptions. Pages use US Letter with one-inch margins. Headings stay with the following text, and table rows stay together.

EPUB produces a reflowable ebook with heading navigation and active links. For braille publications, see Braille exports.

## Word and PowerPoint

### Importing Word documents

Choose Import in the Library and select a .docx file. Headings, lists, tables, quotations, code, links, and footnotes convert to Markdown. Bold, italic, strikethrough, and underline carry over. Underline uses the <u> tag.

Attached images are saved alongside the Markdown file. Review the reported images that need descriptions. Tracked changes import as the text with edits accepted.

### Word Export

To export your open document, choose File Actions > Share > Word Document. To combine documents, choose Export Compilation… on a folder and select Word Document. When the file is ready, share it or choose Save to Files.

Headings become Word heading styles, lists become Word lists, and tables use their first row as column headings. Links and supported text formatting are retained. Quotes and code blocks receive paragraph styles.

Task items begin with Completed or Not completed. Markdown footnotes become editable Word footnotes. Repeated references point to the same note.

Settings > Export > Thematic separator chooses a centered decoration for Markdown thematic breaks such as --- on their own line. None omits the separator. The same choice applies to Plain Text and to compilations unless the selected Word stylesheet specifies thematicBreak.

Choose Word Stylesheet in the exporter to apply a named JSON stylesheet.

### Word Stylesheet

Choose a stylesheet with the wheel picker when exporting a Word document or compilation. Standard Word output uses normal formatting. Your selection is remembered for the next Word export.

In Files, add named JSON files to Word Stylesheets in your active ghostWriter storage location. The folder is created when you open Word export options. A Large Print stylesheet is supplied once. Existing word-theme.json files are supported.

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

tableOfContents enables a Word table of contents when present; omit it to leave contents out. Its optional fields are title (1 to 128 characters on one line; default Table of Contents), minimumLevel (default 1), maximumLevel (default 3), pageNumbers (default true), and pageBreakAfter (default true). Heading levels must be from 1 to 6, with minimumLevel no greater than maximumLevel. The contents follows the opening title and any recognized subtitle, excluding both from its entries. An ordinary Heading 2 remains an entry when title/subtitle styles are not both defined. Compilations use their final exported heading levels.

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

Choose Import, select one or more .pptx files, choose the content to include, and select Import as Markdown. Each presentation becomes a separate document in the current folder.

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

For eBraille, select grade 1 or grade 2 and enter the author, producer, copyright date, and whether the export contains the complete document. Enter the date as a year, year and month, or full date, such as 2026, 2026-04, or 2026-04-17.

Additional eBraille details include source work, publisher, rights, subject, description, and education level.

Braille Ready Format creates fixed-layout Unified English Braille with a .brf filename. Choose Braille display or Emboss on paper. Common page uses 40 cells by 25 lines. Select Custom braille page to choose another number of cells and lines. Lists use braille bullets, tables become labeled rows, tasks state Completed or Not completed, and images become labeled descriptions.

For embossed pages, Include braille page numbers places each number at the bottom right and reserves the final line. Turn it off to use every selected line for document content. Set paper size, physical margins, binding margins, and single-sided or interpoint output in the embossing software.

Braille Ready Format writes a link label followed by its address in parentheses. A link whose label is already the address appears once. Internal document links include the link text without the fragment address. eBraille and EPUB retain active links.

Grade 1 is uncontracted Unified English Braille. Grade 2 is contracted Unified English Braille. Code blocks keep their line breaks and spacing and use uncontracted braille.

The app remembers your braille grade, producer name, and last Braille Ready Format layout. A compilation uses one selected braille code for the entire output, including documents whose source languages differ. Page numbering continues across the combined BRF output.
