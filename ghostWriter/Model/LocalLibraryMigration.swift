import Foundation

/// The journal lives outside Documents so it never travels with a library.
/// All moves stay on the same volume. Moving whole folders keeps hidden assets,
/// empty folders, deletion records and document dates together.
nonisolated struct LocalLibraryMigration: Sendable {
    let root: URL
    let journal: URL

    private enum State: Codable {
        case complete
        case moving(UUID, UInt64, [Move])
    }

    private struct Move: Codable {
        let name: String
        let destination: String
        let identity: UInt64
        let fromWrapper: Bool
    }

    var legacy: URL { root.appendingPathComponent("ghostWriter", isDirectory: true) }

    private func save(_ state: State) throws {
        try FileManager.default.createDirectory(
            at: journal.deletingLastPathComponent(), withIntermediateDirectories: true
        )
        try JSONEncoder().encode(state).write(to: journal, options: .atomic)
    }

    private func identity(_ url: URL) throws -> UInt64? {
        do {
            let info = try FileManager.default.attributesOfItem(atPath: url.path)
            guard let type = info[.type] as? FileAttributeType,
                  type == .typeDirectory || type == .typeRegular,
                  let id = info[.systemFileNumber] as? NSNumber else {
                throw CocoaError(.fileReadUnsupportedScheme)
            }
            return id.uint64Value
        } catch CocoaError.fileNoSuchFile { return nil }
          catch CocoaError.fileReadNoSuchFile { return nil }
    }

    private func plan() throws -> State {
        let access = CoordinatedFileAccess()
        guard let wrapperID = try identity(legacy) else { return .complete }
        guard try FileManager.default.attributesOfItem(atPath: legacy.path)[.type] as? FileAttributeType == .typeDirectory else {
            return .complete
        }
        let items = try access.read(at: legacy) {
            try FileManager.default.contentsOfDirectory(at: $0, includingPropertiesForKeys: nil)
        }
        var reserved = Set(items.map { $0.lastPathComponent.lowercased() })
        var moves: [Move] = []
        func available(_ name: String) throws -> String {
            let base = (name as NSString).deletingPathExtension
            let ext = (name as NSString).pathExtension
            var index = 2
            while true {
                let candidate = "\(base) \(index)" + (ext.isEmpty ? "" : "." + ext)
                if !reserved.contains(candidate.lowercased()),
                   try identity(root.appendingPathComponent(candidate)) == nil {
                    reserved.insert(candidate.lowercased())
                    return candidate
                }
                index += 1
            }
        }
        for item in items {
            let name = item.lastPathComponent
            guard let id = try identity(item) else { throw CocoaError(.fileReadNoSuchFile) }
            var target = name
            if name.lowercased() == "inbox" {
                target = try available(name)
            } else if let outside = try identity(root.appendingPathComponent(name)), outside != wrapperID {
                // Preserve the library's relative paths, including image references.
                moves.append(Move(name: name, destination: try available(name),
                                  identity: outside, fromWrapper: false))
            }
            moves.append(Move(name: name, destination: target, identity: id, fromWrapper: true))
        }
        return .moving(UUID(), wrapperID, moves)
    }

    /// A non-nil result requires metadata conversion before finish().
    func prepare(cloudSelected: Bool, afterMove: () throws -> Void = {}) throws -> [String: String]? {
        let access = CoordinatedFileAccess()
        let state: State
        do {
            state = try JSONDecoder().decode(State.self, from: Data(contentsOf: journal))
        } catch CocoaError.fileReadNoSuchFile {
            if cloudSelected {
                // A previous switch may have left local files. Never merge these into iCloud.
                if (try? identity(legacy)) != nil {
                    for name in ["Recently Deleted", "Word Stylesheets"] {
                        try? access.removeEmptyDirectory(at: legacy.appendingPathComponent(name))
                    }
                    try? access.removeEmptyDirectory(at: legacy)
                }
                state = .complete
            } else {
                state = try plan()
            }
            try save(state)
        }
        guard case let .moving(token, wrapperID, moves) = state else { return nil }
        let stage = root.appendingPathComponent("Library-\(token.uuidString)", isDirectory: true)
        if try identity(stage) == nil, try identity(legacy) == wrapperID {
            try access.moveItem(at: legacy, to: stage)
            try afterMove()
        }
        let stagedID = try identity(stage)
        guard stagedID == nil || stagedID == wrapperID else { throw CocoaError(.fileWriteFileExists) }
        var renamed: [String: String] = [:]
        for move in moves {
            for component in [move.name, move.destination] {
                guard !component.isEmpty, !component.contains("/"), !component.contains("\0"),
                      component != ".", component != ".." else { throw CocoaError(.fileReadCorruptFile) }
            }
            guard move.destination.lowercased() != "inbox",
                  move.fromWrapper || move.name.lowercased() != "inbox" else {
                throw CocoaError(.fileReadCorruptFile)
            }
            if move.fromWrapper && move.name != move.destination { renamed[move.name] = move.destination }
            let source = (move.fromWrapper ? stage : root).appendingPathComponent(move.name)
            let destination = root.appendingPathComponent(move.destination)
            if try identity(destination) == move.identity { continue }
            guard stagedID != nil, try identity(source) == move.identity else {
                throw CocoaError(.fileReadNoSuchFile)
            }
            try access.moveItem(at: source, to: destination)
            try afterMove()
            guard try identity(destination) == move.identity else { throw CocoaError(.fileWriteUnknown) }
        }
        if stagedID != nil { try access.removeEmptyDirectory(at: stage) }
        return renamed
    }

    func finish() throws { try save(.complete) }
}

nonisolated struct LocalLibraryKeys {
    let legacy: URL
    let renamed: [String: String]

    func convert(_ key: String) -> String {
        var path = key
        if key == legacy.path { return "." }
        if key.hasPrefix(legacy.path + "/") {
            path = String(key.dropFirst(legacy.path.count + 1))
        } else if key.hasPrefix("/"), let range = key.range(of: "/Documents/ghostWriter/"),
                  UUID(uuidString: (String(key[..<range.lowerBound]) as NSString).lastPathComponent) != nil {
            // An app update can change the data container UUID.
            path = String(key[range.upperBound...])
        }
        if let first = path.split(separator: "/").first, let replacement = renamed[String(first)] {
            return replacement + path.dropFirst(first.count)
        }
        return path
    }

    func convertValues<T>(_ values: [String: T]) -> [String: T] {
        var result = values
        for (key, value) in values {
            let newKey = convert(key)
            if key != newKey {
                result.removeValue(forKey: key)
                if result[newKey] == nil { result[newKey] = value }
            }
        }
        return result
    }
}
