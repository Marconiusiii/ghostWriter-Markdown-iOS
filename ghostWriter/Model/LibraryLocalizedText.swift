import Foundation

nonisolated enum LibraryLocalizedText {
    static func itemCount(_ count: Int, bundle: Bundle = .main, locale: Locale = .current) -> String {
        count == 1
            ? String(localized: "1 item", bundle: bundle, locale: locale)
            : String(localized: "\(count) items", bundle: bundle, locale: locale)
    }

    static func showingItems(_ count: Int, bundle: Bundle = .main, locale: Locale = .current) -> String {
        let items = itemCount(count, bundle: bundle, locale: locale)
        return String(localized: "Showing \(items)", bundle: bundle, locale: locale)
    }

    static func folderDescription(name: String, count: Int, bundle: Bundle = .main, locale: Locale = .current) -> String {
        let items = itemCount(count, bundle: bundle, locale: locale)
        return String(localized: "\(name), folder, \(items)", bundle: bundle, locale: locale)
    }
}
