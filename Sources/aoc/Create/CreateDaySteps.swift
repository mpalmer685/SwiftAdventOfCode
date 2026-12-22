struct CreateSolutionFile: CreateFileStep {
    let containingFolder: String
    let day: Int
    let typeName: String

    var pathFromRoot: String { "\(containingFolder)/\(dayPrefix)\(typeName).swift" }

    private var dayPrefix: String { String(format: "%02d_", day) }

    var content: String {
        """
        import AOCKit

        struct \(typeName): Puzzle {
            static let day = \(day)
        }

        """
    }
}

struct RegisterPuzzle: EditFileStep {
    let pathFromRoot: String
    let typeName: String

    var summary: String { "\(pathFromRoot): register puzzle \(typeName)" }

    var initializer: String { "\(typeName)()," }

    func isPresent(in source: SourceText) throws -> Bool {
        try puzzles(in: source).contains(line: initializer)
    }

    func applied(to source: SourceText) throws -> SourceText {
        try source.inserting(initializer, at: puzzles(in: source).insertionPointAtEnd)
    }

    private func puzzles(in source: SourceText) throws -> ArrayLines {
        try source.array(openedBy: "puzzles: [")
    }
}
