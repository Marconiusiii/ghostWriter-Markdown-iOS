import Foundation

nonisolated enum LocalizedBundledDocument {
    static func url(named name: String, in bundle: Bundle = .main,
                    preferredLanguages: [String] = Locale.preferredLanguages) -> URL? {
        let localizations = Bundle.preferredLocalizations(
            from: bundle.localizations, forPreferences: preferredLanguages
        )
        for language in localizations {
            if let folder = bundle.url(forResource: language, withExtension: "lproj") {
                let file = folder.appendingPathComponent(name).appendingPathExtension("md")
                if FileManager.default.fileExists(atPath: file.path) { return file }
            }
        }
        return bundle.url(forResource: name, withExtension: "md", subdirectory: "Resources")
            ?? bundle.url(forResource: name, withExtension: "md")
    }
}
