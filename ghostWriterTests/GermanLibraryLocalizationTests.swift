import Foundation
import Testing
@testable import ghostWriter

struct GermanLibraryLocalizationTests {
    @Test(arguments: ["de", "de-CH"])
    func countsAndFolderDescriptionsUseGerman(language: String) throws {
        let root = ProcessInfo.processInfo.environment["GHOSTWRITER_TEST_RESOURCES"].map { URL(fileURLWithPath: $0) }
            ?? Bundle.main.bundleURL
        let bundle = try #require(Bundle(url: root.appendingPathComponent(language + ".lproj")))
        let locale = Locale(identifier: language)
        #expect(String(localized: "Documents", bundle: bundle, locale: locale) == "Dokumente")
        for count in [0, 1, 2, 12] {
            let expected = count == 1 ? "1 Objekt" : "\(count) Objekte"
            #expect(LibraryLocalizedText.itemCount(count, bundle: bundle, locale: locale) == expected)
            #expect(LibraryLocalizedText.showingItems(count, bundle: bundle, locale: locale) == "Angezeigt: \(expected)")
            #expect(LibraryLocalizedText.folderDescription(name: "Notizen", count: count, bundle: bundle, locale: locale) == "Notizen, Ordner, \(expected)")
        }
    }
}
