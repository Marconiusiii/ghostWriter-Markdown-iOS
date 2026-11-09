import SwiftUI
import UIKit

struct HelpView: View {
    var onOpenHelpManual: () -> Void = {}
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Button("ghostWriter Help Manual") {
                    onOpenHelpManual()
                    dismiss()
                }
                    .accessibilityLabel("ghostWriter Help Manual")
                ForEach(HelpCategory.all) { category in
                    NavigationLink {
                        HelpCategoryView(category: category)
                    } label: {
                        Text(String(localized: String.LocalizationValue(category.title)))
                    }
                }
            }
            .navigationTitle("Help")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") { dismiss() }
                }
            }
        }
    }
}

private struct HelpCategoryView: View {
    let category: HelpCategory

    var body: some View {
        List(category.topics) { topic in
            if category.topics.count == 1 {
                topicContent(topic)
            } else {
                DisclosureGroup {
                    topicContent(topic)
                } label: {
                    Text(String(localized: String.LocalizationValue(topic.title)))
                        .font(.headline)
                }
            }
        }
        .navigationTitle(String(localized: String.LocalizationValue(category.title)))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func topicContent(_ topic: HelpTopic) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(topic.paragraphs, id: \.self) { paragraph in
                Text(String(localized: String.LocalizationValue(paragraph)))
                    .textSelection(.enabled)
                    .font(.body)
                    .foregroundStyle(Color.ghostText)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(topic.subtopics) { subtopic in
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(subtopic.paragraphs, id: \.self) { paragraph in
                            Text(String(localized: String.LocalizationValue(paragraph)))
                                .textSelection(.enabled)
                                .font(.body)
                                .foregroundStyle(Color.ghostText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if subtopic.offersStylesheetCopy {
                            Button("Copy JSON to Clipboard") {
                                UIPasteboard.general.string = WordExportHelp.example
                                UIAccessibility.post(notification: .announcement, argument: String(localized: "JSON copied to clipboard."))
                            }
                        }
                    }
                    .padding(.vertical, 4)
                } label: {
                    Text(String(localized: String.LocalizationValue(subtopic.title)))
                        .font(.headline)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct HelpTopic: Identifiable {
    let title: String
    let paragraphs: [String]
    var subtopics: [HelpTopic] = []
    var offersStylesheetCopy = false
    var id: String { title }
}

struct HelpCategory: Identifiable {
    let title: String
    let topics: [HelpTopic]
    var id: String { title }

    static let all: [HelpCategory] = [
        HelpCategory(
            title: "Markdown and writing",
            topics: [
                HelpTopic(
                    title: "Getting started with Markdown",
                    paragraphs: [
                        "Leave a blank line between paragraphs. Begin a heading with a number sign and a space, such as # Chapter one. Add another number sign for each deeper level, up to six.",
                        "Use **two asterisks** for bold or *one asterisk* for italic. Begin a list item with a hyphen and a space or a number followed by a period and a space.",
                        "Open File Actions > Markdown Reference for examples you can copy."
                    ]
                ),
                HelpTopic(
                    title: "Creating and opening documents",
                    paragraphs: [
                        "Choose New in the Library to create a document in the current folder. Select a document to open it.",
                        "Choose New Folder, enter its name, and set New documents to Use app setting, Ask for a name, or Use today’s date. To change it later, open the folder’s actions and choose New document settings. Each folder has its own choice. Use app setting follows When Starting a New Document in Settings.",
                        "Choose Import to copy files into the current folder. Word and PowerPoint files become Markdown documents. A numbered filename distinguishes copies with the same name."
                    ]
                ),
                HelpTopic(
                    title: "Writing and editing",
                    paragraphs: [
                        "Open File Actions for saving, sharing, Find and Replace, Jump to Line, and Markdown Reference. File Actions dismisses the keyboard. Choose Cancel to close the sheet.",
                        "Choose Insert to add formatting at the cursor or apply it to selected text. For Link, enter the link text and its destination. For Table, enter the column count and row count, including the header row.",
                        "To move to a line, choose File Actions > Jump to Line, enter its number, and choose Jump."
                    ]
                ),
                HelpTopic(
                    title: "Footnotes",
                    paragraphs: [
                        "Place the cursor after the text you want to annotate. Choose Insert > Footnote, enter the note, and choose Insert. Continue writing after the reference or edit the definition at the end of the document.",
                        "To type a note, write a reference such as [^source] in the text. On a separate line, write [^source]: followed by the note. Use the same label to refer to the note again. Indent continuation lines by four spaces or a tab.",
                        "Render and HTML provide a link to each note and a return link for each reference. Word exports editable footnotes. Compilations match each reference to its definition in the same source document."
                    ]
                ),
                HelpTopic(
                    title: "Lists and indentation",
                    paragraphs: [
                        "When Automatic Lists is enabled, pressing Return after a bullet, numbered item, or task continues that list. Press Return on an empty list item to end the list.",
                        "Use Indent and Outdent above the on-screen keyboard to change the nesting level of the current line or selected lines. Choose tabs, two spaces, or four spaces in Settings > Editing."
                    ]
                ),
                HelpTopic(
                    title: "Outline and formatted preview",
                    paragraphs: [
                        "Choose Outline, then a heading to move the cursor to that section.",
                        "Choose Render to read the formatted document."
                    ]
                ),
                HelpTopic(
                    title: "Images and descriptions",
                    paragraphs: [
                        "Choose Insert, then Image from Files or Image from Photo Library to attach a picture. Enter alternative text describing what the image communicates, or mark it decorative if it adds no information. The image is stored with the document and referenced in its Markdown.",
                        "Image from Web inserts a link to an image at an http:// or https:// address. Rendering may contact that website to load the image, and the image remains dependent on its availability.",
                        "Choose Tactile Graphic for an SVG, PNG, or JPG prepared for tactile presentation. Supply a description so readers can understand its purpose."
                    ]
                )
            ]
        ),
        HelpCategory(
            title: "Library and storage",
            topics: [
                HelpTopic(
                    title: "Saving and storage",
                    paragraphs: [
                        "ghostWriter saves your writing after you pause typing and when the app enters the background. Choose File Actions > Save Now for an immediate save. The Help Manual prompts you to save edits when you leave.",
                        "Choose Settings > Files > Document Storage to select on-device or iCloud storage. Open the ghostWriter folder in Files to access your Markdown files. Use Import to copy documents from another Files provider."
                    ]
                ),
                HelpTopic(
                    title: "Finding and organizing documents",
                    paragraphs: [
                        "Search in the Library checks document names and contents.",
                        "Use Sort to choose Sort By and Sort Order. The Library and each folder remember their own sorting choices. Last Opened sorts by when documents were most recently opened in the editor.",
                        "Choose Manual sorting to arrange items yourself. With Search cleared and at least two items available, choose Edit, move items with the reorder controls, then choose Done Editing. Folders and unpinned documents can be arranged together.",
                        "Pin keeps documents at the beginning of the document group. In Manual order, pinned documents can be reordered within their own group.",
                        "Touch and hold a file or folder to open its actions, or use its VoiceOver Actions. These include renaming, moving, and deleting; files also offer actions such as duplication and sharing.",
                        "Delete moves an item to Deleted. Restore returns it to its previous folder if that folder still exists, or to Documents otherwise. Deleting and restoring a folder keeps its contents together. Permanent deletion cannot be undone."
                    ]
                ),
                HelpTopic(
                    title: "File word count",
                    paragraphs: [
                        "Choose Word Count in a file’s actions to count its words, sentences, and characters. Characters include Markdown punctuation, spaces, and line breaks. You can count any individual file, including one excluded from compilations."
                    ]
                ),
                HelpTopic(
                    title: "Folder statistics",
                    paragraphs: [
                        "Choose Total Word Count in a folder’s actions to count the included Markdown files in that folder and its subfolders. The result shows words, sentences, characters, and the number of documents counted.",
                        "Choose Cancel to stop counting. Partial total lists any files the app could not read."
                    ]
                ),
                HelpTopic(
                    title: "Touch gestures",
                    paragraphs: [
                        "Swipe left on a document for Share and Delete or right for Pin or Unpin. Retry Download appears after a failed download.",
                        "Swipe left on a folder for Move and Delete or right for Rename. Touch and hold an item for its full actions menu."
                    ]
                )
            ]
        ),
        HelpCategory(
            title: "Accessibility and Settings",
            topics: [
                HelpTopic(
                    title: "VoiceOver",
                    paragraphs: [
                        "In Settings > VoiceOver Settings, choose Editor Verbosity. Light announces list changes, indentation, and Insert actions. Full also announces completed Markdown structures. Choose Off to silence these editing announcements.",
                        "Use File List Verbosity to choose Creation Dates, Modified Dates, and Compilation Status for Library rows. Compilation Status shows a circled checkmark or minus and reports Included in Compilations or Excluded from Compilations.",
                        "Turn on Heading Swipe Navigation to move between headings in the editor. With the three-finger gestures available, swipe right for the next heading or left for the previous heading. Braille Screen Input uses its own gestures.",
                        "Open VoiceOver Actions on a file, folder, or open folder’s heading for its commands."
                    ]
                ),
                HelpTopic(
                    title: "Keyboard shortcuts",
                    paragraphs: [
                        "Enable Keyboard Shortcuts under Editing in Settings to use the app’s hardware keyboard commands.",
                        "In the Library, Command-N creates a document, Command-O imports files, and Command-comma opens Settings.",
                        "In the editor, use Command-S for Save Now, Command-F for Find and Replace, Command-R for Render, Command-Shift-O for Outline, Command-Shift-I for Insert, Command-J for Jump to Line, and Command-W to close the editor.",
                        "Press Escape to dismiss the editor keyboard."
                    ]
                ),
                HelpTopic(
                    title: "Settings",
                    paragraphs: [
                        "When App Opens selects the Library, a new document, or your last document. When Starting a New Document sets the default naming choice.",
                        "Under Editing, choose Indentation, Automatic Lists, and Keyboard Shortcuts. Under Appearance, choose Theme and Editor Font.",
                        "Enable Status Bar and choose Customize Status Bar to select the information below the editor. Turn on Sentences to show the sentence count. Enable Render Sound to play a sound when rendering.",
                        "Under Export, choose Use smart punctuation and Thematic separator. Choose Set eBraille Defaults for metadata to reuse in new exports."
                    ]
                )
            ]
        ),
        HelpCategory(
            title: "Sharing and compilations",
            topics: [
                HelpTopic(
                    title: "Sharing a document",
                    paragraphs: [
                        "In the editor, choose File Actions > Share, then an export format. When the output is ready, choose an app or Save to Files from the Share Sheet. Library file actions also offer sharing.",
                        "Choose Markdown to continue editing the source, Plain Text for text without Markdown marks, HTML for a web document, Word Document for a Word file, or PDF for fixed pages. EPUB is a reflowable ebook, PowerPoint is a presentation, and eBraille and Braille Ready Format provide braille output.",
                        "To combine several documents into one output, use Export Compilation… on their folder."
                    ]
                ),
                HelpTopic(
                    title: "Compilation Export",
                    paragraphs: CompilationHelp.paragraphs
                ),
                HelpTopic(
                    title: "Smart punctuation in exports",
                    paragraphs: CompilationHelp.smartPunctuation
                ),
                HelpTopic(
                    title: "Text, PDF, and ebook formats",
                    paragraphs: [
                        "Markdown retains editable Markdown syntax. A compilation combines the sources into normalized Markdown, which can change syntax and spacing. If assets are included in a ZIP, extract it and keep the files together.",
                        "Plain Text removes Markdown syntax while retaining readable structure. Level 1 and 2 headings are underlined, deeper headings state their level, lists keep bullets and numbers, and tables become aligned columns.",
                        "Settings > Export > Thematic separator replaces Markdown thematic breaks with your chosen decoration in Plain Text and Word exports. None omits them. Plain Text centers the characters with spaces within 72 columns; their appearance depends on the font and app used to read the file.",
                        "When exporting HTML or PDF, turn on Table of Contents before choosing Export and share…. The toggle is off by default and is also available for compilations. The contents uses all nonempty heading levels in their final exported order, omits the opening title, and is omitted if no entries remain. HTML places a collapsed Table of Contents disclosure after the opening title. Activate its summary to show or hide the nested heading links. PDF adds linked entries with final page numbers and begins the remaining content on a new page after the contents. A following Heading 2 is an ordinary contents entry in these formats.",
                        "HTML preserves document structure, embeds supported attached images, and retains image descriptions. Choose Standard or ghostWriter with the HTML style picker when exporting a document or compilation. The ghostWriter style automatically follows the reader’s light or dark appearance. Its styling is included in the exported file and works offline. Text size follows the app used to open it.",
                        "PDF produces tagged, fixed pages with headings, lists, tables, and image descriptions. Pages use US Letter with one-inch margins. Headings stay with the following text, and table rows stay together.",
                        "EPUB produces a reflowable ebook with heading navigation and active links. For braille publications, see Braille exports."
                    ]
                )
            ]
        ),
        HelpCategory(
            title: "Word and PowerPoint",
            topics: [
                HelpTopic(
                    title: "Importing Word documents",
                    paragraphs: [
                        "Choose Import in the Library and select a .docx file. Headings, lists, tables, quotations, code, links, and footnotes convert to Markdown. Bold, italic, strikethrough, and underline carry over. Underline uses the <u> tag.",
                        "Attached images are saved alongside the Markdown file. Review the reported images that need descriptions. Tracked changes import as the text with edits accepted."
                    ]
                ),
                HelpTopic(
                    title: "Word Export",
                    paragraphs: WordExportHelp.workflow
                ),
                HelpTopic(
                    title: "Word Stylesheet",
                    paragraphs: WordExportHelp.theme,
                    subtopics: [
                        HelpTopic(
                            title: "Word Stylesheet reference",
                            paragraphs: WordExportHelp.reference + WordExportHelp.advanced,
                            offersStylesheetCopy: true
                        )
                    ]
                ),
                HelpTopic(
                    title: "PowerPoint import",
                    paragraphs: [
                        "Choose Import, select one or more .pptx files, choose the content to include, and select Import as Markdown. Each presentation becomes a separate document in the current folder.",
                        "Select slide text, tables, images, speaker notes, formatting, and links as needed. Additional choices include hidden slides, decorative images, slide numbers, dates, and headers and footers. For speaker notes with slide titles, select Speaker notes and turn off Slide text, Tables, and Images.",
                        "A title slide supplies Heading 1. Other slide titles become Heading 2. Untitled slides use their original slide number. Speaker notes follow three asterisks on their own line.",
                        "Lists keep their nesting. Merged tables become labeled rows. Images retain available descriptions. Review object order in slides with multiple columns.",
                        "Use an unlocked .pptx file up to 512 MiB, with up to 500 slides and 4,096 internal entries."
                    ]
                ),
                HelpTopic(
                    title: "PowerPoint export",
                    paragraphs: [
                        "PowerPoint creates a widescreen .pptx presentation. A level 1 heading before the first slide titles the presentation. Content before the first level 2 heading appears on the title slide. Each level 2 heading begins and titles a new slide. Deeper headings and paragraphs become slide text. Put three asterisks on a line by themselves to begin speaker notes, which continue until the next level 2 heading.",
                        "PowerPoint keeps bulleted and numbered lists, including nested levels. Task lists become list items beginning with Completed or Not completed. Links remain clickable, including links inside table cells. Quotes become paragraphs introduced by Quote, and code blocks become monospaced text without syntax highlighting.",
                        "PowerPoint tables become editable tables with a header row. Column alignment, supported text formatting, and links are retained. Tables use the selected theme, and text wraps inside cells. Tables and surrounding text stay in Markdown order. Images referenced inside cells appear as separate slide pictures. Tables in speaker notes remain labeled text rows.",
                        "PowerPoint includes attached images from Files or the Photo Library and PNG, JPEG, or SVG images linked with HTTPS addresses. Images retain their alternative text. SVG images become high-resolution PNG pictures, preserving their colors and transparency. Unavailable, invalid, or oversized images are skipped while the rest of the presentation exports.",
                        "PowerPoint allows up to four included images per slide. If a slide contains too much text, too many images, or a table that is too wide or tall, divide the content with another level 2 heading.",
                        "Choose Presentation theme and Font family to set the presentation’s appearance. These choices are remembered for future exports. Themes affect slide backgrounds, text, and links; image colors are unchanged."
                    ]
                )
            ]
        ),
        HelpCategory(
            title: "Braille exports",
            topics: [
                HelpTopic(
                    title: "Braille exports",
                    paragraphs: [
                        "Choose eBraille for a reflowable braille publication with heading navigation and active links, or Braille Ready Format for fixed-layout braille. The output filenames end in .ebrl and .brf respectively.",
                        "For eBraille, select grade 1 or grade 2 and enter the author, producer, copyright date, and whether the export contains the complete document. Enter the date as a year, year and month, or full date, such as 2026, 2026-04, or 2026-04-17.",
                        "Additional eBraille details include source work, publisher, rights, subject, description, and education level.",
                        "Braille Ready Format creates fixed-layout Unified English Braille with a .brf filename. Choose Braille display or Emboss on paper. Common page uses 40 cells by 25 lines. Select Custom braille page to choose another number of cells and lines. Lists use braille bullets, tables become labeled rows, tasks state Completed or Not completed, and images become labeled descriptions.",
                        "For embossed pages, Include braille page numbers places each number at the bottom right and reserves the final line. Turn it off to use every selected line for document content. Set paper size, physical margins, binding margins, and single-sided or interpoint output in the embossing software.",
                        "Braille Ready Format writes a link label followed by its address in parentheses. A link whose label is already the address appears once. Internal document links include the link text without the fragment address. eBraille and EPUB retain active links.",
                        "Grade 1 is uncontracted Unified English Braille. Grade 2 is contracted Unified English Braille. Code blocks keep their line breaks and spacing and use uncontracted braille.",
                        "The app remembers your braille grade, producer name, and last Braille Ready Format layout. A compilation uses one selected braille code for the entire output, including documents whose source languages differ. Page numbering continues across the combined BRF output."
                    ]
                )
            ]
        )
    ]
}
