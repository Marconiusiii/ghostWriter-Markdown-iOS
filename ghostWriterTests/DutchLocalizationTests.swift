import Foundation
import Testing
@testable import ghostWriter

struct DutchLocalizationTests {
    @Test func dutchLibraryAndResources() throws {
        let folder = try #require(Bundle.main.url(forResource: "nl", withExtension: "lproj"))
        let bundle = try #require(Bundle(url: folder))
        let locale = Locale(identifier: "nl-NL")
        #expect(LibraryLocalizedText.itemCount(1, bundle: bundle, locale: locale) == "1 onderdeel")
        #expect(LibraryLocalizedText.folderDescription(name: "Reizen", count: 2, bundle: bundle,
                                                       locale: locale) == "Reizen, map, 2 onderdelen")
        #expect(bundle.localizedString(forKey: "Dutch translation", value: nil, table: nil) == "Nederlandse vertaling")
        for name in ["Welcome to ghostWriter Markdown", "ghostWriter Help Manual"] {
            let url = try #require(LocalizedBundledDocument.url(named: name, preferredLanguages: ["nl-NL"]))
            #expect(url.path.contains("nl.lproj"))
            let text = try String(contentsOf: url, encoding: .utf8)
            #expect(text.contains("Bestandsacties"))
        }
    }

    @Test func dutchFootnotes() {
        var mark = FootnoteMark(kind: .definition, label: "route", number: 1, occurrence: 2)
        #expect(mark.navigationText(language: "nl-NL").first?.text == "Voetnoot 1: ")
        mark.kind = .returns
        #expect(mark.navigationText(language: "nl").map(\.text) == [" Terug naar 1a", " Terug naar 1b"])
    }
}
