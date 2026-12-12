import Foundation
import Testing
import ZIPFoundation
@testable import ghostWriter

struct USEnglishBrailleTests {
    @Test(arguments: [BrailleGrade.usGrade1, .usGrade2])
    func exportsSelectedCode(_ grade: BrailleGrade) async throws {
        let translator = LiblouisBridge.shared
        let decimal = try await translator.translate("3.5", grade: grade)
        #expect(decimal == "⠼⠉⠨⠑")
        let phrase = try await translator.translate("by the", grade: grade)
        let contracted = grade == .usGrade2
        #expect(phrase.replacingOccurrences(of: "⠀", with: " ") == (contracted ? "⠴⠮" : "⠃⠽ ⠞⠓⠑"))
        #expect(BrailleGrade.suggested(for: "en-US", englishDefault: grade) == grade)

        let brf = try await BRFWriter.write(markdown: "by the", title: "Sample", grade: grade,
                                            pageSetup: .standard, translator: translator)
        #expect(String(decoding: brf, as: UTF8.self).contains(contracted ? "0!" : "BY THE"))
        let metadata = EBrailleMetadata(creator: "Author", transcriber: "Author", grade: grade, copyrightYear: "2026")
        let data = try await EBrailleWriter.write(title: "Sample", markdown: "by the", metadata: metadata,
                                                 translator: translator, documentLanguage: "en-US")
        let archive = try Archive(data: data, accessMode: .read)
        let entry = try #require(archive["package.opf"])
        var bytes = Data()
        _ = try archive.extract(entry) { bytes.append($0) }
        let package = String(decoding: bytes, as: UTF8.self)
        #expect(package.contains(contracted ? "EBAE grade2" : "EBAE grade1"))
        #expect(package.contains("en-Brai-US"))
    }
}
