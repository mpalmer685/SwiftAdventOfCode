import Foundation

struct SourceText {
    private let lines: [String]
    private let path: String

    init(_ text: String, path: String) {
        lines = text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        self.path = path
    }

    private init(lines: [String], path: String) {
        self.lines = lines
        self.path = path
    }

    var text: String {
        lines.joined(separator: "\n")
    }

    func contains(line: String) -> Bool {
        lines.index(ofLine: line) != nil
    }

    func array(
        openedBy opening: String,
        after: String? = nil,
    ) throws(ScaffoldError) -> ArrayLines {
        var startIndex: Int?
        if let after {
            guard let searchStart = lines.index(ofLine: after) else {
                throw .lineNotFound(path: path, line: after)
            }
            startIndex = lines.dropFirst(searchStart).index(ofLine: opening)
        } else {
            startIndex = lines.index(ofLine: opening)
        }

        guard let startIndex else {
            throw .lineNotFound(path: path, line: opening)
        }
        let indent = lines[startIndex].indent
        let end = "\(indent)]"
        guard let endIndex = lines.dropFirst(startIndex).firstIndex(where: { $0.hasPrefix(end) })
        else {
            throw .closingNotFound(path: path, opening: opening)
        }

        return .init(
            path: path,
            lines: lines[startIndex + 1 ..< endIndex],
            indentLevel: indent.count + 4,
        )
    }

    func insertionPoint(afterLastLineStartingWith prefix: String) throws(ScaffoldError)
        -> InsertionPoint
    {
        guard let lineIndex = lines.lastIndexOfLine(withPrefix: prefix) else {
            throw .noLineWithPrefix(path: path, prefix: prefix)
        }
        return .init(lineIndex: lineIndex + 1, indent: lines[lineIndex].indent)
    }

    func inserting(_ block: String, at point: InsertionPoint) -> SourceText {
        var lines = lines
        let toInsert = block
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.isEmpty ? $0 : point.indent + $0 }
            .map(String.init)
        lines.insert(contentsOf: toInsert, at: point.lineIndex)
        return .init(lines: lines, path: path)
    }
}

struct ArrayLines {
    private let path: String
    private let lines: ArraySlice<String>
    private let indentLevel: Int

    init(path: String, lines: ArraySlice<String>, indentLevel: Int) {
        self.path = path
        self.lines = lines
        self.indentLevel = indentLevel
    }

    var insertionPointAtEnd: InsertionPoint {
        .init(lineIndex: lines.endIndex, indent: .init(repeating: " ", count: indentLevel))
    }

    func contains(line: String) -> Bool {
        lines.index(ofLine: line) != nil
    }

    func insertionPoint(beforeLineStartingWith prefix: String) throws(ScaffoldError)
        -> InsertionPoint
    {
        guard let lineIndex = lines.firstIndexOfLine(withPrefix: prefix) else {
            throw .noLineWithPrefix(path: path, prefix: prefix)
        }
        return .init(lineIndex: lineIndex, indent: lines[lineIndex].indent)
    }

    func insertionPoint(afterLastLineStartingWith prefix: String) throws(ScaffoldError)
        -> InsertionPoint
    {
        guard let lineIndex = lines.lastIndexOfLine(withPrefix: prefix) else {
            throw .noLineWithPrefix(path: path, prefix: prefix)
        }
        return .init(lineIndex: lineIndex + 1, indent: lines[lineIndex].indent)
    }
}

private extension BidirectionalCollection where Element == String {
    func firstIndexOfLine(withPrefix prefix: String) -> Index? {
        firstIndex { $0.trimmingCharacters(in: .whitespaces).hasPrefix(prefix) }
    }

    func lastIndexOfLine(withPrefix prefix: String) -> Index? {
        lastIndex { $0.trimmingCharacters(in: .whitespaces).hasPrefix(prefix) }
    }

    func index(ofLine line: String) -> Index? {
        firstIndex { l in l.trimmingCharacters(in: .whitespaces) == line }
    }
}

private extension String {
    var indentSize: Int {
        prefix(while: \.isWhitespace).count
    }

    var indent: Substring {
        .init(repeating: " ", count: indentSize)
    }
}

struct InsertionPoint {
    let lineIndex: Int
    let indent: Substring
}

enum ScaffoldError: LocalizedError {
    case lineNotFound(path: String, line: String)
    case closingNotFound(path: String, opening: String)
    case noLineWithPrefix(path: String, prefix: String)

    var errorDescription: String? {
        switch self {
            case let .lineNotFound(path, line):
                "\(path): couldn't find line `\(line)`"
            case let .closingNotFound(path, opening):
                "\(path): couldn't find closing bracket for array opening with `\(opening)`"
            case let .noLineWithPrefix(path, prefix):
                "\(path): couldn't find line with prefix `\(prefix)`"
        }
    }
}
