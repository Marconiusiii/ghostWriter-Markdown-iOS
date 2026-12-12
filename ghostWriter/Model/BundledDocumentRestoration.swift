import Foundation

@MainActor
enum BundledDocumentRestoration {
    struct Result: Identifiable {
        let id = UUID()
        var added: [URL] = []
        var error: String?
    }

    /// Explicit restoration always adds copies through the store's normal
    /// collision-safe creation path. Automatic first-launch rules stay separate.
    static func restore(in store: DocumentStore, bundle: Bundle = .main,
                        preferredLanguages: [String] = Locale.preferredLanguages) async -> Result {
        var result = Result()
        let names = [WelcomeDocument.name, HelpManualDocument.name]
        var documents: [(name: String, markdown: String)] = []
        // Read both resources before creating either file.
        for name in names {
            do {
                guard let url = LocalizedBundledDocument.url(named: name, in: bundle, preferredLanguages: preferredLanguages) else {
                    result.error = String(localized: "Could not find the helper file \(name). Update ghostWriter in the App Store and try again.")
                    return result
                }
                documents.append((name, try String(contentsOf: url, encoding: .utf8)))
            } catch {
                result.error = String(localized: "Could not read the helper file \(name). Update ghostWriter in the App Store and try again.")
                return result
            }
        }
        for document in documents {
            guard let url = await store.createDocument(named: document.name, contents: document.markdown, in: store.directory) else {
                let detail = store.lastError ?? String(localized: "Check document storage in Settings and try again.")
                store.lastError = nil
                result.error = String(localized: "Could not restore \(document.name). \(detail)")
                break
            }
            result.added.append(url)
        }
        await store.refreshAsynchronously()
        return result
    }
}
