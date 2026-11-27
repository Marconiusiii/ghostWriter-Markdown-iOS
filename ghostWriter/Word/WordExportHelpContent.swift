import Foundation

nonisolated enum WordExportHelp {
    static let workflow = [
        "To export your open document, choose File Actions > Share > Word Document. To combine documents, choose Export Compilation… on a folder and select Word Document. When the file is ready, share it or choose Save to Files.",
        "You can continue working with the structure you set up in Markdown. Use Word’s heading navigation to move between sections, edit list items, or add rows to a table. The first row contains your column headings. Links and text formatting carry over, and quotes and code blocks have their own paragraph styles.",
        "Task items begin with Completed or Not completed. Markdown footnotes become editable Word footnotes. Repeated references point to the same note.",
        "Settings > Export > Thematic separator chooses a centered decoration for Markdown thematic breaks such as --- on their own line. None omits the separator. The same choice applies to Plain Text and to compilations unless the selected Word stylesheet specifies thematicBreak.",
        "Choose Word Stylesheet in the exporter to apply a named JSON stylesheet."
    ]

    static let theme = [
        "A Word stylesheet lets you reuse formatting across documents. For example, you could give a set of handouts larger type and wider line spacing. When exporting a document or compilation, choose Large Print, Standard Word output, or your own stylesheet in the Word Stylesheet picker. Your choice carries over to the next Word export.",
        "To add your own stylesheet, first open the Word export options. In Files, open the Word Stylesheets folder in your active ghostWriter storage location and place your JSON file there. Give it a name you’ll recognize in the picker. You can also use an existing word-theme.json file.",
        "The exporter checks the files and explains invalid or unavailable choices. Correct the reported problem or choose Standard Word output. A selected file is read again at export time so changes apply to the next export.",
        "Optional title and subtitle definitions format only an opening Heading 1 immediately followed by Heading 2, allowing blank lines. Both definitions must be present. When the pair qualifies, its Heading 1 supplies the title even if the filename is different. Any intervening content, a missing definition, or a missing heading leaves both headings with standard formatting. They remain Word Heading 1 and Heading 2 for structure and heading navigation.",
        "In compilations, only the first source document can supply the opening title and subtitle pair. Preserve individual document heading structure must be on. Use headings from the source text for the pair.",
        "A stylesheet can override the global thematic separator for Word, add paragraph indentation and pagination, and supply headers, footers, and page numbers. Plain Text continues using the global thematic separator. Fonts are not embedded, so Word may substitute an unavailable font."
    ]

    static let reference = [
        "Every style sheet must contain version with the number 1. Optional top-level fields are body, headings, quote, code, list, table, page, title, subtitle, thematicBreak, header, footer, differentFirstPage, paragraphAfterHeading, metadata, and tableOfContents. Use the exact field names and capitalization. The headings object accepts keys 1 through 6, written in quotes, to style the resulting Word heading levels after any compilation heading changes.",
        "The body, each heading, quote, code, list, and table objects accept font, size, color, bold, italic, spaceBefore, spaceAfter, lineSpacing, and alignment. Font is a name such as Georgia or Arial, with 1 to 128 characters and no control characters. Size is 1 to 200 points and is rounded to the nearest half point. Color is six hexadecimal digits without #, such as 203864. Bold and italic are true or false, without quotes.",
        "SpaceBefore and spaceAfter set paragraph spacing from 0 to 720 points. Use the JSON spellings spaceBefore and spaceAfter, starting with a lowercase s. LineSpacing is a multiplier from 0.5 to 5, such as 1.5 for one-and-a-half spacing; its JSON spelling is lineSpacing. Alignment is left, center, right, or justify, in quotes. Spacing and alignment in code apply to code-block paragraphs; inline code uses only the font, size, color, bold, and italic settings.",
        "The page object accepts width, height, top, right, bottom, and left, all in points. There are 72 points in an inch. Width and height must each be 144 to 1584 points. Margins must each be 0 to 720 points and must leave at least 72 points of content width and height. Without page settings, Word output uses US Letter, 612 by 792 points, with 72-point margins. Paragraph and page measurements are rounded to the nearest twentieth of a point.",
        "Body settings are inherited by paragraph styles unless a more specific style supplies its own setting. Standard heading sizes, bold headings, and monospaced code remain unless overridden in their respective objects. List settings style list text and paragraphs; numbering, starting numbers, and nesting still follow the source. Table settings style table text and paragraphs; table borders and header-row structure retain the standard output.",
        "Keep the JSON file at or below 64 KiB. Include only the settings you want to change. Unknown fields, unsupported versions, incorrect value types, and out-of-range values prevent Word export and produce an error. Correct the named setting in word-theme.json and export again, or choose Standard Word output. JSON requires double quotes around field names and text values; comments and trailing commas are not allowed."
    ]

    static let advanced = [
        "tableOfContents enables a Word table of contents when present; omit it to leave contents out. Its optional fields are title (1 to 128 characters on one line; default Table of Contents, localized to the app language), minimumLevel (default 1), maximumLevel (default 3), pageNumbers (default true), and pageBreakAfter (default true). Heading levels must be from 1 to 6, with minimumLevel no greater than maximumLevel. The contents follows the opening title and any recognized subtitle, excluding both from its entries. An ordinary Heading 2 remains an entry when title/subtitle styles are not both defined. Compilations use their final exported heading levels.",
        "The table of contents includes links. In Word, update the entire table after opening or editing the document to calculate its page numbers.",
        "widowControl asks Word to keep at least two paragraph lines together at the top and bottom of a page. keepLinesTogether asks Word to keep a paragraph on one page when it fits. These differ from keepWithNext, which keeps a paragraph with the next paragraph. Set them on body or on a specific paragraph style. Word determines pagination using the fonts and page settings available when the document is opened.",
        "paragraphAfterHeading contains headingLevels, a nonempty array of distinct numbers from 1 to 6, and firstLineIndent, a number from 0 to 720 points. For example, set headingLevels to [1, 2] and firstLineIndent to 0 to remove indentation from the first body paragraph after Heading 1 or Heading 2 while body.firstLineIndent supplies the normal indent. Blank paragraphs are ignored. A new heading replaces the previous heading; a list, table, quote, code block, image, or thematic break ends the rule. The rule applies to body paragraphs within the same source document. Heading levels are the resulting Word levels after compilation heading changes.",
        "For placeholders, give header or footer a template instead of text and pageNumber. A template accepts up to 1024 characters on one line, with placeholders {{title}}, {{subtitle}}, {{author}}, {{heading1}}, {{heading2}}, {{pageNumber}}, and {{date}}. Names are case-sensitive. Unknown placeholders and unmatched double braces are errors. Existing text remains literal and never expands placeholders.",
        "metadata accepts optional title, subtitle, and author strings, each at most 1024 characters on one line. The title placeholder uses metadata.title or the export title when omitted. Subtitle and author use the corresponding metadata values, or empty text when omitted. Metadata supplies export information without inserting a title page or changing Markdown. It is separate from the title and subtitle paragraph styles. Missing values leave surrounding template punctuation in place. The date placeholder is the export date in UTC, written as YYYY-MM-DD.",
        "The pageNumber placeholder creates a Word PAGE field. heading1 and heading2 create Word STYLEREF fields that use the exported Heading 1 and Heading 2 styles. In Word print layout, these look for the first matching heading on the page, then preceding pages, then following pages. A heading level absent from the document produces empty text. Word evaluates these fields as it lays out the document; other readers or previews may show cached values. Update fields in Word before final printing or sharing. Optional title and subtitle formatting retains heading structure and therefore still participates in heading fields.",
        "Paragraph styles accept firstLineIndent in points from 0 to 720, plus true or false for pageBreakBefore, pageBreakAfter, keepWithNext, widowControl, and keepLinesTogether. Omit a property to inherit its value. Page break after inserts a page break after the paragraph. The table object does not accept pageBreakBefore or pageBreakAfter; page breaks are not inserted inside table cells. Heading styles can use keepWithNext to stay with the following paragraph.",
        "Optional title and subtitle objects accept the same properties as other paragraph styles. Define both to enable opening-pair formatting. The default example and Large Print stylesheet omit both.",
        "thematicBreak accepts behavior set to separator, omit, or pageBreak. For separator, supply text containing 1 to 128 characters on one line. Omit text for the other behaviors. If thematicBreak is absent, the global thematic separator applies.",
        "header and footer each accept text, pageNumber, and alignment. Text is literal text of at most 1024 characters on one line. pageNumber is true or false and appends an automatic Word page number after the text. Include any wanted space in the text, such as Page followed by a space. Alignment is left, center, or right; the default is left.",
        "Set differentFirstPage to true to leave the first page's header and footer blank. Headers, footers, and page numbering apply to the whole exported document, including compilations. Header and footer distances are 18 points from the page edge; leave sufficient page margins for their text. Use heading placeholders for running chapter headings."
    ]

    static let example = """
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
    """
}
