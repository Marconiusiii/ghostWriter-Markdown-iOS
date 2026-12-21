import Foundation
import Testing
import ZIPFoundation
@testable import ghostWriter

struct DutchBrailleTests {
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
