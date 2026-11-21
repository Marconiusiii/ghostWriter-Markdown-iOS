import Foundation
import Testing
import ZIPFoundation
@testable import ghostWriter

struct GermanBrailleTests {
    private let grades: [BrailleGrade] = [.germanGrade0, .germanGrade1, .germanGrade2]

    @Test func germanMetadataAndSuggestedGrade() {
        for (number, grade) in grades.enumerated() {
            #expect(grade.systemName == "German grade\(number)")
            #expect(grade.languageTag == "de")
        }
        #expect(BrailleGrade.germanGrade0.tableName == "de-g0.utb")
        #expect(BrailleGrade.germanGrade1.tableName == "de-g1.ctb")
        #expect(BrailleGrade.germanGrade2.tableName == "de-g2.ctb")
        #expect(BrailleGrade.suggested(for: "de-CH", englishDefault: .grade2) == .germanGrade1)
    }

    @Test func tablesTranslateDistinctGermanGrades() async throws {
        var results: [String] = []
        for grade in grades {
            let result = try await LiblouisBridge.shared.translate("der Mensch und die Sprache", grade: grade)
            #expect(!result.isEmpty)
            #expect(result.unicodeScalars.allSatisfy { (0x2800...0x283F).contains($0.value) || $0 == " " })
            results.append(result)
        }
        #expect(Set(results).count == 3)
        let letters = try await LiblouisBridge.shared.translate("äöüß", grade: .germanGrade0)
        #expect(letters == "\u{281C}\u{282A}\u{2833}\u{282E}")
    }

    @Test func eachGermanGradeExportsBRFAndEBraille() async throws {
        let markdown = "# Ausflug\n\nDie Straße führt über den Fluss.[^1]\n\n## Fußnoten\n\n[^1]: Der Weg ist öffentlich."
        for grade in grades {
            let brf = try await BRFWriter.write(markdown: markdown, title: "Ausflug", grade: grade,
                                               pageSetup: .standard, translator: LiblouisBridge.shared)
            #expect(!brf.isEmpty)
            #expect(brf.allSatisfy { (32...95).contains($0) || [10, 12, 13].contains($0) })
            let data = try await EBrailleWriter.write(title: "Ausflug", markdown: markdown,
                metadata: EBrailleMetadata(creator: "Test", transcriber: "Test", grade: grade, copyrightYear: "2026"),
                translator: LiblouisBridge.shared, documentLanguage: "de-CH")
            let archive = try Archive(data: data, accessMode: .read)
            let entry = try #require(archive["package.opf"])
            var bytes = Data()
            _ = try archive.extract(entry) { bytes.append($0) }
            let package = String(decoding: bytes, as: UTF8.self)
            #expect(package.contains(grade.systemName))
            #expect(package.contains("de-Brai-CH"))
        }
    }

    @Test func codeTypeformSuppressesGermanContractions() async throws {
        let text = "mensch und sprache"
        for grade in [BrailleGrade.germanGrade1, .germanGrade2] {
            let plain = try await LiblouisBridge.shared.translate(text, grade: grade)
            let code = try await LiblouisBridge.shared.translate(
                BrailleTranslationInput(text: text, typeforms: Array(repeating: .noContract, count: text.utf16.count)),
                grade: grade)
            #expect(code.count > plain.count)
            #expect(code.count == text.count)
        }
    }

    @Test func swissGermanUsesGermanBundledDocuments() throws {
        for name in ["Welcome to ghostWriter Markdown", "ghostWriter Help Manual"] {
            let url = try #require(LocalizedBundledDocument.url(named: name, preferredLanguages: ["de-CH"]))
            #expect(url.path.contains("de.lproj"))
            #expect(try String(contentsOf: url, encoding: .utf8).contains("Überschrift"))
        }
        let folder = try #require(Bundle.main.url(forResource: "de", withExtension: "lproj"))
        let bundle = try #require(Bundle(url: folder))
        #expect(bundle.localizedString(forKey: "Close", value: nil, table: nil) == "Schließen")
        #expect(bundle.localizedString(forKey: "editorVerbosity.light", value: nil, table: nil) == "Knapp")
    }
}
