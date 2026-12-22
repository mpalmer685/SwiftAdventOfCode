struct CreateEventFile: CreateFileStep {
    init(year: Int) {
        self.year = String(year)
    }

    private let year: String

    var moduleName: String { "AdventOfCode\(year)" }

    var pathFromRoot: String { "Sources/\(moduleName)/aoc\(year).swift" }

    var content: String {
        """
        import AOCKit

        public let aoc\(year) = AdventOfCodeEvent(
            year: \(year),
            puzzles: [
            ],
        )

        """
    }
}

struct AddPackageTarget: EditFileStep {
    let moduleName: String
    let pathFromRoot = "Package.swift"

    var summary: String { "\(pathFromRoot): add target \(moduleName)" }

    func isPresent(in source: SourceText) throws -> Bool {
        try targets(in: source).contains(line: #"name: "\#(moduleName)","#)
    }

    func applied(to source: SourceText) throws -> SourceText {
        try source.inserting(
            """
            .target(
                name: "\(moduleName)",
                dependencies: ["AOCKit"],
            ),
            """,
            at: targets(in: source)
                .insertionPoint(beforeLineStartingWith: ".executableTarget("),
        )
    }

    private func targets(in source: SourceText) throws -> ArrayLines {
        try source.array(openedBy: "targets: [")
    }
}

struct AddPackageProduct: EditFileStep {
    let moduleName: String
    let pathFromRoot = "Package.swift"

    var summary: String { "\(pathFromRoot): add product \(moduleName)" }

    func isPresent(in source: SourceText) throws -> Bool {
        try products(in: source).contains(line: #"name: "\#(moduleName)","#)
    }

    func applied(to source: SourceText) throws -> SourceText {
        try source.inserting(
            """
            .library(
                name: "\(moduleName)",
                targets: ["\(moduleName)"],
            ),
            """,
            at: products(in: source).insertionPoint(beforeLineStartingWith: ".executable("),
        )
    }

    private func products(in source: SourceText) throws -> ArrayLines {
        try source.array(openedBy: "products: [")
    }
}

struct AddExecutableDependency: EditFileStep {
    let moduleName: String
    let pathFromRoot = "Package.swift"

    var summary: String { "\(pathFromRoot): add executable dependency \(moduleName)" }

    var moduleListing: String { "\"\(moduleName)\"," }

    func isPresent(in source: SourceText) throws -> Bool {
        try executableDependencies(in: source).contains(line: moduleListing)
    }

    func applied(to source: SourceText) throws -> SourceText {
        try source.inserting(
            moduleListing,
            at: executableDependencies(in: source)
                .insertionPoint(afterLastLineStartingWith: "\"AdventOfCode"),
        )
    }

    private func executableDependencies(in source: SourceText) throws -> ArrayLines {
        try source.array(openedBy: "dependencies: [", after: ".executableTarget(")
    }
}

struct AddEventImport: EditFileStep {
    let moduleName: String
    let pathFromRoot = "Sources/aoc/AOCCommand.swift"

    var summary: String { "AOCCommand.swift: import \(moduleName)" }

    var importStatement: String { "import \(moduleName)" }

    func isPresent(in source: SourceText) throws -> Bool {
        source.contains(line: importStatement)
    }

    func applied(to source: SourceText) throws -> SourceText {
        try source.inserting(
            importStatement,
            at: source.insertionPoint(afterLastLineStartingWith: "import AdventOfCode"),
        )
    }
}

struct AddEvent: EditFileStep {
    init(year: Int) {
        self.year = String(year)
    }

    private let year: String
    let pathFromRoot = "Sources/aoc/AOCCommand.swift"
    let summary = "AOCCommand.swift: add event instance"

    var eventInstanceName: String { "aoc\(year)," }

    func isPresent(in source: SourceText) throws -> Bool {
        try instances(in: source).contains(line: eventInstanceName)
    }

    func applied(to source: SourceText) throws -> SourceText {
        try source.inserting(eventInstanceName, at: instances(in: source).insertionPointAtEnd)
    }

    private func instances(in source: SourceText) throws -> ArrayLines {
        try source.array(openedBy: "static let events: [AdventOfCodeEvent] = [")
    }
}
