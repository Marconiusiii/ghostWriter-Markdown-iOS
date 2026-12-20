import SwiftUI
import UIKit

struct HelpView: View {
    var onOpenHelpManual: () -> Void = {}
    @Environment(\.dismiss) private var dismiss
    @Environment(DocumentStore.self) private var store
    private enum Destination: Hashable {
        case category(String), restore
    }
    @State private var categoryPath: [String] = []
    @AccessibilityFocusState(for: .voiceOver) private var focusedTopic: Destination?
    @State private var restoringDocuments = false
    @State private var restorationResult: BundledDocumentRestoration.Result?
    @State private var confirmingRestoration = false

    var body: some View {
        NavigationStack(path: $categoryPath) {
            List {
                Button("ghostWriter Help Manual") {
                    onOpenHelpManual()
                    dismiss()
                }
                .accessibilityLabel("ghostWriter Help Manual")
                .ghostControlRows()
                ForEach(HelpCategory.all) { category in
                    NavigationLink(value: category.id) {
                        Text(String(localized: String.LocalizationValue(category.title)))
                            .ghostHeading()
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    }
                    .accessibilityFocused($focusedTopic, equals: .category(category.id))
                }
                .ghostControlRows()
                Section("Helper Files") {
                    Button { confirmingRestoration = true } label: {
                        Text("Restore Helper Files").ghostActionLabel(primary: true, surface: .panelBackground)
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets())
                    .accessibilityHint("Restores Help and Welcome files to the Library")
                    .disabled(restoringDocuments)
                    .accessibilityFocused($focusedTopic, equals: .restore)
                }
                .ghostControlRows()
            }
            .ghostControlList()
            .navigationDestination(for: String.self) { id in
                if let category = HelpCategory.all.first(where: { $0.id == id }) {
                    HelpCategoryView(category: category)
                }
            }
            .alert("Restore Helper Files?", isPresented: $confirmingRestoration) {
                Button("Restore") {
                    restoringDocuments = true
                    Task {
                        restorationResult = await BundledDocumentRestoration.restore(in: store)
                        restoringDocuments = false
                    }
                }
                Button("Cancel", role: .cancel) { focusedTopic = .restore }
            } message: {
                Text("Fresh copies of the Help and Welcome files will be added to your Library. Existing files and edits will be preserved.")
            }
            .sheet(item: $restorationResult, onDismiss: { focusedTopic = .restore }) { result in
                HelperFileResultView(result: result)
            }
            .navigationTitle("Help")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") { dismiss() }
                }
                .ghostToolbarItem()
            }
        }
        .onChange(of: categoryPath) { previous, current in
            if current.isEmpty, let id = previous.last { focusedTopic = .category(id) }
        }
    }
}

private struct HelperFileResultView: View {
    let result: BundledDocumentRestoration.Result
    @Environment(\.dismiss) private var dismiss

    private var heading: LocalizedStringKey {
        if result.error == nil { return "Helper Files Restored" }
        return result.added.isEmpty ? "Unable to Restore Helper Files" : "Some Helper Files Restored"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(heading)
                    .font(.title2.bold())
                    .foregroundStyle(Color.ghostAccent)
                    .accessibilityAddTraits(.isHeader)
                if !result.added.isEmpty {
                    Text("The following files were added to your Library.")
                    ForEach(result.added, id: \.self) { url in
                        Text(verbatim: url.lastPathComponent)
                    }
                }
                if let error = result.error {
                    Text(error)
                }
                Button { dismiss() } label: {
                    Text("Done").ghostActionLabel(primary: true)
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .ghostColumn()
        .ghostScreen()
    }
}

private struct HelpCategoryView: View {
    let category: HelpCategory

    var body: some View {
        List(category.topics) { topic in
            if category.topics.count == 1 {
                topicContent(topic)
                    .ghostControlRows()
            } else {
                DisclosureGroup {
                    topicContent(topic)
                } label: {
                    Text(String(localized: String.LocalizationValue(topic.title)))
                        .ghostHeading()
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .ghostControlRows()
            }
        }
        .ghostControlList()
        .navigationTitle(String(localized: String.LocalizationValue(category.title)))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func topicContent(_ topic: HelpTopic) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(topic.paragraphs, id: \.self) { paragraph in
                Text(String(localized: String.LocalizationValue(paragraph)))
                    .textSelection(.enabled)
                    .lineSpacing(3)
                    .font(.body)
                    .foregroundStyle(Color.ghostText)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(topic.subtopics) { subtopic in
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(subtopic.paragraphs, id: \.self) { paragraph in
                            Text(String(localized: String.LocalizationValue(paragraph)))
                                .textSelection(.enabled)
                                .lineSpacing(3)
                                .font(.body)
                                .foregroundStyle(Color.ghostText)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if subtopic.offersStylesheetCopy {
                            Button {
                                UIPasteboard.general.string = WordExportHelp.example
                                UIAccessibility.post(notification: .announcement, argument: String(localized: "JSON copied to clipboard."))
                            } label: {
                                Text("Copy JSON to Clipboard").ghostActionLabel(surface: .panelBackground)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                } label: {
                    Text(String(localized: String.LocalizationValue(subtopic.title)))
                        .ghostHeading()
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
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
                        "Markdown lets you format a document as you write in plain text. You can type a heading or a list using a few punctuation marks, then choose Render to read the formatted result.",
                        "Press Return twice to start a new paragraph. The blank line tells Markdown where one paragraph ends and the next begins.",
                        "For a heading, type a number sign and a space before the words, as in # Meeting notes. Within that section, you could use ## Decisions and ## Next steps. Each additional number sign takes you one level deeper, up to Heading 6.",
                        "Put two asterisks on each side of a word for bold, or one on each side for italic. To start a list, type a hyphen and a space for bullets or 1. and a space for numbered items.",
                        "You can also choose formatting from Insert. For examples you can copy into your document, open File Actions > Markdown Reference."
                    ]
                ),
                HelpTopic(
                    title: "Creating and opening documents",
                    paragraphs: [
                        "Choose New in the Library to create a document in your current folder. To return to something you’ve written, select its name in the Library.",
                        "Choose New Folder to create a folder in your current location. When you create a folder, you can choose how you’d like to name the documents you create there. Enter the folder name, then choose an option under “New documents.”",
                        "“Use app setting” follows your choice under “When Starting a New Document” in Settings.",
                        "“Ask for a name” lets you enter a name each time you create a document in this folder.",
                        "“Use today’s date” names each new document in this folder with the current date.",
                        "You can change this at any time. Open the folder’s actions and choose “New document settings.”",
                        "To bring in an existing file, open the folder where you’d like to keep it and choose Import. You can select Markdown, plain text, Word, or PowerPoint files. Word and PowerPoint files become Markdown documents. If a filename is already in use, the imported copy gets a number.",
						"When you import one file, ghostWriter opens it in the editor. If an import message appears, dismiss it to start editing. When you import several files, choose the one you want to open from the Library.",
                        "Imported Markdown, text, and Word files can be up to 128 MiB. For larger documents, split the content into smaller files before importing.",
                        "In Help, choose Restore Helper Files, then Restore to add fresh copies of the Help and Welcome files to your Library in the current app language. If a filename is already in use, the new copy gets a number."
                    ]
                ),
                HelpTopic(
                    title: "Writing and editing",
                    paragraphs: [
                        "You can use Insert as you write or select words you’ve already written and apply formatting to them. For example, to link the words “meeting agenda” to a website, select those words and choose Insert > Link. They’ll be filled in as the link text. Enter the web address as the destination.",
                        "To organize information into a table, choose Table in Insert and enter the number of columns and rows. Count the header row as your first row. For a schedule with a header and three appointments, enter four rows.",
                        "Open File Actions when you want to save, share, find and replace text, or look up Markdown syntax. Opening File Actions dismisses the keyboard. Choose Cancel to close the sheet.",
                        "If someone gives you a line number to review, choose File Actions > Jump to Line. Enter the number and choose Jump to place the cursor on that line."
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
                        "Outline lists the headings you’ve written, in document order, along with their levels. If you’re taking meeting notes and want to add a decision, choose Outline, then your Decisions heading. The cursor moves there so you can continue writing.",
                        "Choose Render when you’d like to read the formatted document. You can navigate its headings, read a table, or follow a footnote and return to the sentence it came from."
                    ]
                ),
                HelpTopic(
                    title: "HTML and CSS in your document",
                    paragraphs: [
                        "Write HTML alongside Markdown, then choose Render to review it. You can use headings, paragraphs, emphasis, links, images, lists, tables, subscript, superscript, and details disclosures. Put HTML examples inside backticks or a fenced code block to display the code instead.",
                        "Add a style block to write CSS, or use a style attribute on an HTML element:",
                        "<style>\nh2 { color: navy; }\n</style>\n\n<h2>My heading</h2>\n<p style=\"font-style: italic;\">A styled paragraph.</p>",
                        "In File Actions, choose Base Style. Standard supplies a neutral stylesheet, ghostWriter supplies the app's document theme, and None starts with browser defaults. Authored CSS applies after the selected stylesheet, following normal CSS precedence. Save the choice, then choose Render to review it. This choice also sets the initial style for HTML export.",
                        "Style blocks do not appear as document text or headings. A Markdown level-one heading or an HTML h1 supplies the document's visible title; when neither exists, the document name supplies it. Outline includes authored HTML headings.",
                        "Use <details> with a <summary> to create an expandable section. The summary names the section; the remaining content appears when you expand it in Render.",
                        "Scripts, event handlers, embedded pages, and form controls are not supported in rendered documents. Use native document HTML for structure and CSS for presentation."
                    ]
                ),
                HelpTopic(
                    title: "Images and descriptions",
                    paragraphs: [
                        "Choose Insert, then Image from Files or Image from Photo Library to attach a picture. Enter alternative text describing what the image communicates, or mark it decorative if it adds no information. The image is stored with the document and referenced in its Markdown.",
						"When you attach an image or import pictures from Word or PowerPoint, ghostWriter saves them in a folder beside your Markdown file. For example, the pictures for Garden.md go in Garden-images. If you move or copy the document in Files, keep the image folder beside it and leave the folder name unchanged.",
						"In a Word or PowerPoint import, you might see `![Red rose][image-1]` where a picture belongs. The first pair of brackets contains the image description. The second points to a matching line at the end of the document, such as `[image-1]: Garden-images/rose.jpg`. This relative path tells ghostWriter to look in Garden-images for rose.jpg, starting from the folder that contains Garden.md.",
                        "Image from Web inserts a link to an image at an http:// or https:// address. Rendering may contact that website to load the image, and the image remains dependent on its availability.",
                        "Choose Tactile Graphic for an SVG, PNG, or JPG prepared for tactile presentation. Supply a description so readers can understand its purpose.",
                        "Attached images can be up to 10 MiB and 40 megapixels each. Reduce larger images before inserting them."
                    ]
                ),
                HelpTopic(
                    title: "Footnotes",
                    paragraphs: [
                        "A footnote gives you a place for a source or a side comment while keeping the sentence easy to follow. Place the cursor where you want the reference, choose Insert > Footnote, enter the note, and choose Insert. The first note adds a Footnotes heading at the end of your document. You can rename that heading and edit the definitions beneath it. Your cursor stays just after the reference so you can keep writing.",
                        "You can also type a footnote yourself. For example, add [^map] after a walking direction. On a separate line, type [^map]: Route checked against the city trail map. The label connects the direction to its source. For a longer note, indent each continuation line by four spaces or a tab.",
                        "In Render, HTML, and EPUB, follow a reference to its entry in the numbered list of notes. If the first note is cited twice, its references are 1a and 1b. To resume at the second reference, choose the return arrow labeled 1b. Its link name is “Return to 1b.” PDF collects notes at the end of each source document. Word places editable footnotes on the page containing the first reference. When combining documents, each document’s labels refer to its own notes."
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
                        "If you remember a phrase from a document, enter it in Library Search. Search checks both the filenames and the text inside your documents.",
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
                        "To check the length of several documents together, choose Total Word Count in their folder’s actions. The total includes Markdown files in nested folders and follows your saved compilation choices. The result shows words, sentences, characters, and the number of documents counted.",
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
                        "In the Library, Command-N creates a document, Command-Shift-I imports files, and Command-comma opens Settings.",
                        "In the editor, use Command-S for Save Now, Command-Shift-F for Find and Replace, Command-R for Render, Command-Shift-O for Outline, Command-Shift-I for Insert, Command-Shift-J for Jump to Line, and Command-W to close the editor.",
                        "Press Escape to dismiss the editor keyboard."
                    ]
                ),
                HelpTopic(
                    title: "Settings",
                    paragraphs: [
                        "Choose where you’d like to begin under When App Opens. You can start in the Library, create a new document, or pick up where you left off in your last document. When Starting a New Document sets the default naming choice.",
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
                        "HTML preserves document structure, embeds supported attached images, and retains image descriptions. In the HTML style picker, choose None to omit the app stylesheet, Standard for a simple theme, or ghostWriter for the app theme. The ghostWriter style follows the reader's light or dark appearance. Standard and ghostWriter include their styles in the exported file and work offline. Text size follows the app used to open it.",
                        "In HTML output, choose Complete document for a standalone web page or Content only to paste into an existing page. Content only omits the document wrapper and app stylesheet. Authored style blocks and inline styles are retained. Both Copy HTML Source and Export and share… use this choice. Web image links remain linked to their original URLs. Heading links work with or without a Table of Contents.",
                        "Complete HTML exports place authored style blocks in the head, after any selected app stylesheet. Choosing None preserves your CSS while omitting the app stylesheet. EPUB also retains supported HTML and authored CSS; its appearance depends on the reading app. In compilations, authored styles apply to the combined document.",
                        "Choose Copy HTML Source to copy the selected HTML output as plain text, including its tags, with your selected style and Table of Contents options. Paste it into a code editor or an HTML source field. Choose Export and share… to save or share the HTML file. Copying includes embedded images, but does not copy separate linked attachments; use the exported files when you need those attachments.",
                        "PDF produces tagged, fixed pages with headings, lists, tables, and image descriptions. Pages use US Letter with one-inch margins. Headings stay with the following text, and table rows stay together.",
                        "When using VoiceOver on macOS with a one-page PDF, activating a footnote link or its return link may leave the reading cursor on the source link or move it near the target. Navigation to the exact note or reference is unreliable.",
                        "EPUB produces a reflowable ebook with heading navigation and active links. For braille publications, see Braille exports.",
                        "Word, PDF, PowerPoint, plain text, and braille exports use document structure rather than CSS layout. They preserve supported headings, paragraphs, emphasis, links, lists, tables, and image descriptions. Details disclosures become ordinary sections: the summary becomes a heading and all enclosed content is included, even when the disclosure is collapsed in Render. Nested disclosures become deeper subsections, up to heading level six. CSS colors, positioning, and other visual rules are not translated into these formats."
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
                        "Your imported copy keeps footnote references in the text and collects their definitions at the end. Tracked changes read as they would with the edits accepted.",
                        "Attached images are saved alongside the Markdown file with their descriptions. If an image needs a description, the import result identifies it so you can add one.",
                        "Linked images in Word files must be inside the same folder as the Word file or one of its subfolders. Place those images there before importing, or embed them in the Word document."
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
                        "To turn a slide deck into notes you can edit, choose Import and select the .pptx file. Choose the content you want, then Import as Markdown. You can select several presentations at once. Each becomes a separate document in the current folder.",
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
                        "For eBraille, select a braille code and enter the author, producer, copyright date, and whether the export contains the complete document. Enter the date as a year, year and month, or full date, such as 2026, 2026-04, or 2026-04-17.",
                        "Additional eBraille details include source work, publisher, rights, subject, description, and education level.",
                        "Braille Ready Format creates fixed-layout braille with a .brf filename. Choose Braille display or Emboss on paper. Common page uses 40 cells by 25 lines. Select Custom braille page to choose another number of cells and lines. Lists use braille bullets, tables become labeled rows, tasks state Completed or Not completed, and images become labeled descriptions.",
                        "For embossed pages, Include braille page numbers places each number at the bottom right and reserves the final line. Turn it off to use every selected line for document content. Set paper size, physical margins, binding margins, and single-sided or interpoint output in the embossing software.",
                        "Braille Ready Format writes a link label followed by its address in parentheses. A link whose label is already the address appears once. Internal document links include the link text without the fragment address. eBraille and EPUB retain active links.",
                        "Choose Unified English Braille, US English braille (EBAE), or Spanish braille in grade 1 or grade 2, or German grade 0 (Basisschrift), grade 1 (Vollschrift), or grade 2 (Kurzschrift). German grade 0 is uncontracted, grade 1 is partially contracted, and grade 2 is contracted. German documents initially suggest grade 1. Code blocks keep their line breaks and spacing and use uncontracted braille.",
                        "The app remembers your braille grade, producer name, and last Braille Ready Format layout. A compilation uses one selected braille code for the entire output, including documents whose source languages differ. Page numbering continues across the combined BRF output."
                    ]
                )
            ]
        )
    ]
}
