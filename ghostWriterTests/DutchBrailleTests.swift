import Foundation
import Testing
import ZIPFoundation
@testable import ghostWriter

struct DutchBrailleTests {
    @Test(arguments: [BrailleGrade.dutchUncontracted, .grade1])
    func listMarkersFollowTheSelectedTable(_ grade: BrailleGrade) async throws {
        let markdown = """
        - fiets
          - fiets fiets fiets fiets

        1. fiets
        """
        let dutch = grade == .dutchUncontracted
        let marker = dutch ? "-" : "_4"
        let cells = dutch ? "\u{2824}" : "\u{2838}\u{2832}"
        let translator = LiblouisBridge.shared
        let number = try await translator.translate("1.", grade: grade)
        let asciiNumber = try BRFWriter.asciiBraille(number)
        let (lines, content) = try await exportList(markdown, grade: grade)
        #expect(lines.contains("\(marker) FIETS"))
        #expect(lines.contains("  \(marker) FIETS"))
        #expect(lines.contains("    FIETS"))
        #expect(lines.allSatisfy { $0.count <= 14 })
        #expect(lines.contains("\(asciiNumber) FIETS"))
        #expect(content.components(separatedBy: ">\(cells)\u{2800}").count == 3)
        #expect(content.contains("text-indent: -2ch\">\(cells)\u{2800}"))
        #expect(content.contains(">\(number)\u{2800}"))
    }

    @Test func dutchListEmphasis() async throws {
        for (markup, form) in [("**kaas**", BrailleTypeform.bold), ("*kaas*", .italic)] {
            let (lines, content) = try await exportList("- \(markup)", grade: .dutchUncontracted)
            let input = BrailleTranslationInput(text: "kaas", typeforms: Array(repeating: form, count: 4))
            let word = try await LiblouisBridge.shared.translate(input, grade: .dutchUncontracted)
            let ascii = try BRFWriter.asciiBraille(word)
            #expect(ascii != "KAAS")
            #expect(lines.contains("- \(ascii)"))
            #expect(content.contains(">\u{2824}\u{2800}\(word)"))
        }
    }

    private func exportList(_ markdown: String, grade: BrailleGrade) async throws -> ([String], String) {
        let brf = try await BRFWriter.write(markdown: markdown, title: "Test", grade: grade,
            pageSetup: .init(cellsPerLine: 14), translator: LiblouisBridge.shared)
        let lines = String(decoding: brf, as: UTF8.self).split(whereSeparator: \.isNewline).map(String.init)
        let data = try await EBrailleWriter.write(title: "Test", markdown: markdown,
            metadata: EBrailleMetadata(creator: "Test", transcriber: "Test", grade: grade, copyrightYear: "2026"),
            translator: LiblouisBridge.shared, documentLanguage: "en-US")
        let archive = try Archive(data: data, accessMode: .read)
        let entry = try #require(archive["content.xhtml"])
        var bytes = Data()
        _ = try archive.extract(entry) { bytes.append($0) }
        return (lines, String(decoding: bytes, as: UTF8.self))
    }

    @Test func dutchTableAndSixDotOutput() async throws {
        let grade = BrailleGrade.dutchUncontracted
        #expect(grade.tableName == "nl-NL-g0.utb")
        for tag in ["nl", "nl-NL", "nl-BE"] {
            #expect(BrailleGrade.suggested(for: tag, englishDefault: .grade2) == grade)
        }
        let word = try await LiblouisBridge.shared.translate("fiets", grade: grade)
        #expect(word == "⠋⠊⠑⠞⠎")
        let line = try await LiblouisBridge.shared.translate("IJsselmeer, één café en 12 fietsen.", grade: grade)
        #expect(!line.isEmpty)
        #expect(line.unicodeScalars.allSatisfy { (0x2800...0x283F).contains($0.value) || $0 == " " })
    }

    @Test func dutchExports() async throws {
        let markdown = "# Fietstocht\n\n- [x] Fiets langs het IJsselmeer.[^1]\n\n## Voetnoten\n\n[^1]: Neem de dijk."
        let brf = try await BRFWriter.write(markdown: markdown, title: "Fietstocht",
            grade: .dutchUncontracted, pageSetup: .standard, translator: LiblouisBridge.shared)
        #expect(!brf.isEmpty)
        #expect(brf.allSatisfy { (32...95).contains($0) || [10, 12, 13].contains($0) })
        let data = try await EBrailleWriter.write(title: "Fietstocht", markdown: markdown,
            metadata: EBrailleMetadata(creator: "Test", transcriber: "Test", grade: .dutchUncontracted,
                                       copyrightYear: "2026"),
            translator: LiblouisBridge.shared, documentLanguage: "nl-NL")
        let archive = try Archive(data: data, accessMode: .read)
        let entry = try #require(archive["package.opf"])
        var bytes = Data()
        _ = try archive.extract(entry) { bytes.append($0) }
        let package = String(decoding: bytes, as: UTF8.self)
        #expect(package.contains("Dutch grade1"))
        #expect(package.contains("nl-Brai-NL"))
        #expect(package.contains("Nederlands brailledocument"))
    }
}
