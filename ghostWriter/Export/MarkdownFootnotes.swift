import Foundation

/// Labels belong to a source file; numbers and anchor IDs belong to the export.
nonisolated struct FootnoteMark: Equatable, Sendable {
    enum Kind: Sendable { case reference, definition, returns }
    var kind: Kind
    var label: String
    var number = 0
    var occurrence = 0

    var text: String {
        switch kind {
        case .reference: return "[\(number)]"
        case .definition: return "Footnote \(number): "
        case .returns: return ""
        }
    }

    var markdown: String {
        switch kind {
        case .reference: return "[^\(label)]"
        case .definition: return "[^\(label)]: "
        case .returns: return ""
        }
    }

    var html: String {
        let target = "footnote-\(number)"
        switch kind {
        case .reference:
            return "<sup><a id=\"\(target)-ref-\(occurrence)\" href=\"#\(target)\">Footnote \(number)</a></sup>"
        case .definition:
            return "<strong id=\"\(target)\" tabindex=\"-1\">Footnote \(number):</strong> "
        case .returns:
            guard occurrence > 0 else { return "" }
            return (1...occurrence).map { index in
                let text = occurrence == 1 ? "Return to reference \(number)" : "Return to reference \(number), occurrence \(index)"
                return " <a href=\"#\(target)-ref-\(index)\">\(text)</a>"
            }.joined()
        }
    }
}

nonisolated struct MarkdownFootnotes {
    var definitions: [String: String] = [:]
    var labels: [String] = []

    init(lines: inout [String]) {
        var kept: [String] = []
        var fence: (Character, Int)?
        var index = 0
        while index < lines.count {
            let line = lines[index]
            index += 1
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if let first = trimmed.first, first == "`" || first == "~" {
                let count = trimmed.prefix { $0 == first }.count
                if count >= 3 {
                    if let open = fence {
                        if open.0 == first, count >= open.1, trimmed.dropFirst(count).isEmpty { fence = nil }
                    } else { fence = (first, count) }
                    kept.append(line); continue
                }
            }
            guard fence == nil, let match = line.firstMatch(of: /^ {0,3}\[\^([^\s\[\]]+)\]:[ \t]*(.*)$/) else {
                kept.append(line); continue
            }
            let label = String(match.1)
            guard definitions[label] == nil else { kept.append(line); continue }
            var body = [String(match.2)]
            while index < lines.count {
                let next = lines[index]
                if next.hasPrefix("    ") { body.append(String(next.dropFirst(4))) }
                else if next.hasPrefix("\t") { body.append(String(next.dropFirst())) }
                else if next.isEmpty, index + 1 < lines.count,
                        lines[index + 1].hasPrefix("    ") || lines[index + 1].hasPrefix("\t") { body.append("") }
                else { break }
                index += 1
            }
            labels.append(label)
            definitions[label] = body.joined(separator: "\n")
            kept.append("") // Retain the paragraph boundary.
        }
        lines = kept
    }

    func registering(in links: [String: String]) -> [String: String] {
        links.merging(Dictionary(uniqueKeysWithValues: labels.map { ("^" + $0, "") })) { _, note in note }
    }

    func document(_ input: [ExportBlock], links: [String: String], offset: Int, prefix: String) -> ExportDocument {
        guard !labels.isEmpty else { return ExportDocument(blocks: input) }
        var numbers: [String: Int] = [:], occurrences: [String: Int] = [:], order: [String] = []
        func number(_ label: String) -> Int {
            if let n = numbers[label] { return n }
            let n = offset + order.count + 1
            order.append(label); numbers[label] = n
            return n
        }
        func spans(_ input: [ExportInline]) -> [ExportInline] {
            input.map {
                switch $0 {
                case .footnote(var mark):
                    mark.number = number(mark.label)
                    occurrences[mark.label, default: 0] += 1
                    mark.occurrence = occurrences[mark.label]!
                    mark.label = prefix + mark.label
                    return .footnote(mark)
                case .strong(let c): return .strong(spans(c))
                case .emphasis(let c): return .emphasis(spans(c))
                case .underline(let c): return .underline(spans(c))
                case .strikethrough(let c): return .strikethrough(spans(c))
                case .link(let d, let c): return .link(destination: d, content: spans(c))
                default: return $0
                }
            }
        }
        func blocks(_ input: [ExportBlock]) -> [ExportBlock] {
            input.map {
                switch $0 {
                case .heading(let n, let c): return .heading(level: n, content: spans(c))
                case .paragraph(let c): return .paragraph(spans(c))
                case .list(var l):
                    for i in l.items.indices {
                        l.items[i].content = spans(l.items[i].content)
                        l.items[i].children = blocks(l.items[i].children)
                    }
                    return .list(l)
                case .table(var t):
                    t.headers = t.headers.map(spans); t.rows = t.rows.map { $0.map(spans) }
                    return .table(t)
                case .blockQuote(let c): return .blockQuote(blocks(c))
                default: return $0
                }
            }
        }
        var body = blocks(input)
        for label in labels { _ = number(label) }
        for label in order {
            let n = numbers[label]!, count = occurrences[label, default: 0]
            let start = FootnoteMark(kind: .definition, label: prefix + label, number: n)
            let end = FootnoteMark(kind: .returns, label: prefix + label, number: n, occurrence: count)
            let content = definitions[label]!.components(separatedBy: "\n").enumerated().flatMap { index, line in
                (index == 0 ? [] : [ExportInline.lineBreak]) + MarkdownInlineParser.parse(line, definitions: links)
            }
            body.append(.paragraph([.footnote(start)] + content + [.footnote(end)]))
        }
        return ExportDocument(blocks: body, footnoteCount: labels.count)
    }
}
