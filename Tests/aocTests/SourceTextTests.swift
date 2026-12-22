@testable import aoc
import Testing

private func source(_ text: String) -> SourceText {
    SourceText(text, path: "Fixture.swift")
}

// MARK: - SourceText

struct SourceTextTests {
    @Test func `text round-trips unchanged`() {
        #expect(source(SourceTextFixture.package).text == SourceTextFixture.package)
    }

    @Test func `text without a trailing newline round-trips unchanged`() {
        let text = "a: [\n]"
        #expect(source(text).text == text)
    }

    @Test func `contains compares whole trimmed lines`() {
        let imports = source(SourceTextFixture.imports)
        #expect(imports.contains(line: "import AOCKit"))
        #expect(!imports.contains(line: "import AOC"))
        #expect(!imports.contains(line: "import AdventOfCode2027"))
    }
}

// MARK: - array(openedBy:after:)

struct SourceTextArrayTests {
    @Test func `insertion point at end is the closing line, indented one level inside`() throws {
        let products = try source(SourceTextFixture.package).array(openedBy: "products: [")
        #expect(products.insertionPointAtEnd.lineIndex == 14)
        #expect(products.insertionPointAtEnd.indent == "        ")
    }

    @Test func `array contains only lines between its brackets`() throws {
        let products = try source(SourceTextFixture.package).array(openedBy: "products: [")
        #expect(products.contains(line: #"name: "AdventOfCode2026","#))
        #expect(!products.contains(line: ".target("))
        #expect(!products.contains(line: #"dependencies: ["AOCKit"],"#))
    }

    @Test func `array includes lines of nested arrays`() throws {
        let targets = try source(SourceTextFixture.package).array(openedBy: "targets: [")
        #expect(targets.contains(line: #""AdventOfCode2026","#))
    }

    @Test func `array finds the first matching opening`() throws {
        let dependencies = try source(SourceTextFixture.package).array(openedBy: "dependencies: [")
        #expect(dependencies.insertionPointAtEnd.lineIndex == 17)
        #expect(dependencies.contains(
            line: #".package(url: "https://github.com/JohnSundell/Files", from: "4.0.0"),"#,
        ))
    }

    @Test func `array with after starts searching below that line`() throws {
        let dependencies = try source(SourceTextFixture.package)
            .array(openedBy: "dependencies: [", after: ".executableTarget(")
        #expect(dependencies.insertionPointAtEnd.lineIndex == 34)
        #expect(dependencies.insertionPointAtEnd.indent == "                ")
        #expect(dependencies.contains(line: #""AdventOfCode2026","#))
        #expect(!dependencies.contains(
            line: #".package(url: "https://github.com/JohnSundell/Files", from: "4.0.0"),"#,
        ))
    }

    @Test func `array opening must equal the whole trimmed line`() throws {
        // Line 21 is `dependencies: ["AOCKit"],`, which starts with `dependencies: [`
        // but isn't equal to it. The match must be line 29.
        let dependencies = try source(SourceTextFixture.package)
            .array(openedBy: "dependencies: [", after: "targets: [")
        #expect(dependencies.insertionPointAtEnd.lineIndex == 34)
    }

    @Test func `array closing may have no trailing comma`() throws {
        let events = try source(SourceTextFixture.events)
            .array(openedBy: "static let events: [AdventOfCodeEvent] = [")
        #expect(events.insertionPointAtEnd.lineIndex == 4)
        #expect(events.insertionPointAtEnd.indent == "        ")
    }

    @Test func `empty array`() throws {
        let puzzles = try source(SourceTextFixture.emptyEvent).array(openedBy: "puzzles: [")
        #expect(puzzles.insertionPointAtEnd.lineIndex == 5)
        #expect(puzzles.insertionPointAtEnd.indent == "        ")
        #expect(!puzzles.contains(line: "puzzles: ["))
        #expect(!puzzles.contains(line: "],"))
    }

    @Test func `array throws when the opening is missing`() {
        let error = #expect(throws: ScaffoldError.self) {
            try source(SourceTextFixture.package).array(openedBy: "plugins: [")
        }
        guard case .lineNotFound = error else {
            Issue.record("Expected lineNotFound, got \(String(describing: error))")
            return
        }
    }

    @Test func `array throws when the after line is missing`() {
        let error = #expect(throws: ScaffoldError.self) {
            try source(SourceTextFixture.package).array(
                openedBy: "dependencies: [",
                after: ".plugin(",
            )
        }
        guard case .lineNotFound = error else {
            Issue.record("Expected lineNotFound, got \(String(describing: error))")
            return
        }
    }

    @Test func `array throws when there is no closing line`() {
        let error = #expect(throws: ScaffoldError.self) {
            try source("    items: [\n        a,\n").array(openedBy: "items: [")
        }
        guard case .closingNotFound = error else {
            Issue.record("Expected closingNotFound, got \(String(describing: error))")
            return
        }
    }

    @Test(arguments: [
        "    items: [\n        a,\n        ],\n", // closing indented deeper
        "    items: [\n        a,\n],\n", // closing indented shallower
    ])
    func `array closing must have exactly the opening's indentation`(text: String) {
        let error = #expect(throws: ScaffoldError.self) {
            try source(text).array(openedBy: "items: [")
        }
        guard case .closingNotFound = error else {
            Issue.record("Expected closingNotFound, got \(String(describing: error))")
            return
        }
    }
}

// MARK: - ArrayLines positions

struct ArrayLinesTests {
    @Test func `before returns the first matching line`() throws {
        let targets = try source(SourceTextFixture.package).array(openedBy: "targets: [")
        let point = try targets.insertionPoint(beforeLineStartingWith: ".target(")
        #expect(point.lineIndex == 19)
        #expect(point.indent == "        ")
    }

    @Test func `before finds a later prefix`() throws {
        let targets = try source(SourceTextFixture.package).array(openedBy: "targets: [")
        let point = try targets.insertionPoint(beforeLineStartingWith: ".executableTarget(")
        #expect(point.lineIndex == 27)
        #expect(point.indent == "        ")
    }

    @Test func `afterLast returns one past the last matching line`() throws {
        let targets = try source(SourceTextFixture.package).array(openedBy: "targets: [")
        let point = try targets.insertionPoint(afterLastLineStartingWith: ".target(")
        #expect(point.lineIndex == 24)
        #expect(point.indent == "        ")
    }

    @Test func `afterLast in a nested array`() throws {
        let dependencies = try source(SourceTextFixture.package)
            .array(openedBy: "dependencies: [", after: ".executableTarget(")
        let point = try dependencies.insertionPoint(afterLastLineStartingWith: #""AdventOfCode"#)
        #expect(point.lineIndex == 33)
        #expect(point.indent == "                ")
    }

    @Test func `before only searches the array`() throws {
        // `.executableTarget(` is in the file, but not in the products array.
        let products = try source(SourceTextFixture.package).array(openedBy: "products: [")
        let error = #expect(throws: ScaffoldError.self) {
            try products.insertionPoint(beforeLineStartingWith: ".executableTarget(")
        }
        guard case .noLineWithPrefix = error else {
            Issue.record("Expected noLineWithPrefix, got \(String(describing: error))")
            return
        }
    }

    @Test func `afterLast only searches the array`() throws {
        let products = try source(SourceTextFixture.package).array(openedBy: "products: [")
        let error = #expect(throws: ScaffoldError.self) {
            try products.insertionPoint(afterLastLineStartingWith: ".target(")
        }
        guard case .noLineWithPrefix = error else {
            Issue.record("Expected noLineWithPrefix, got \(String(describing: error))")
            return
        }
    }
}

// MARK: - SourceText.insertionPoint(afterLastLineStartingWith:)

struct SourceTextInsertionPointTests {
    @Test func `afterLast returns one past the last matching line in the file`() throws {
        let point = try source(SourceTextFixture.imports)
            .insertionPoint(afterLastLineStartingWith: "import AdventOfCode")
        #expect(point.lineIndex == 2)
        #expect(point.indent == "")
    }

    @Test func `afterLast in the file compares trimmed text`() throws {
        let point = try source(SourceTextFixture.package)
            .insertionPoint(afterLastLineStartingWith: ".target(")
        #expect(point.lineIndex == 24)
        #expect(point.indent == "        ")
    }

    @Test func `afterLast in the file throws when no line matches`() {
        let error = #expect(throws: ScaffoldError.self) {
            try source(SourceTextFixture.imports)
                .insertionPoint(afterLastLineStartingWith: "import Foundation")
        }
        guard case .noLineWithPrefix = error else {
            Issue.record("Expected noLineWithPrefix, got \(String(describing: error))")
            return
        }
    }
}

// MARK: - inserting(_:at:)

struct InsertingTests {
    @Test func `inserting a line at the end of a array`() throws {
        let original = source(SourceTextFixture.events)
        let events = try original.array(openedBy: "static let events: [AdventOfCodeEvent] = [")
        let result = original.inserting("aoc2027,", at: events.insertionPointAtEnd)
        #expect(result.text == """
        struct AOCCommand {
            static let events: [AdventOfCodeEvent] = [
                aoc2025,
                aoc2026,
                aoc2027,
            ]
        }

        """)
    }

    @Test func `inserting into an empty array, twice`() throws {
        let original = source(SourceTextFixture.emptyEvent)
        let first = try original.inserting(
            "FirstPuzzle(),",
            at: original.array(openedBy: "puzzles: [").insertionPointAtEnd,
        )
        let second = try first.inserting(
            "SecondPuzzle(),",
            at: first.array(openedBy: "puzzles: [").insertionPointAtEnd,
        )
        #expect(second.text == """
        import AOCKit

        public let aoc2027 = AdventOfCodeEvent(
            year: 2027,
            puzzles: [
                FirstPuzzle(),
                SecondPuzzle(),
            ],
        )

        """)
    }

    @Test func `inserting a multi-line block keeps its relative indentation`() throws {
        let original = source(SourceTextFixture.smallPackage)
        let targets = try original.array(openedBy: "targets: [")
        let result = try original.inserting("""
        .target(
            name: "AdventOfCode2027",
            dependencies: ["AOCKit"],
        ),
        """, at: targets.insertionPoint(beforeLineStartingWith: ".executableTarget("))
        #expect(result.text == """
        let package = Package(
            targets: [
                .target(
                    name: "AdventOfCode2026",
                    dependencies: ["AOCKit"],
                ),
                .target(
                    name: "AdventOfCode2027",
                    dependencies: ["AOCKit"],
                ),
                .executableTarget(
                    name: "aoc",
                ),
            ],
        )

        """)
    }

    @Test func `a line from an inserted block can be found in the result`() throws {
        // A rerun decides an edit is already in place by finding one of its lines.
        let original = source(SourceTextFixture.smallPackage)
        let targets = try original.array(openedBy: "targets: [")
        let result = try original.inserting("""
        .target(
            name: "AdventOfCode2027",
            dependencies: ["AOCKit"],
        ),
        """, at: targets.insertionPoint(beforeLineStartingWith: ".executableTarget("))
        #expect(try result.array(openedBy: "targets: [")
            .contains(line: #"name: "AdventOfCode2027","#))
    }

    @Test func `inserting after the last matching line`() throws {
        let original = source(SourceTextFixture.imports)
        let result = try original.inserting(
            "import AdventOfCode2027",
            at: original.insertionPoint(afterLastLineStartingWith: "import AdventOfCode"),
        )
        #expect(result.text == """
        import AdventOfCode2025
        import AdventOfCode2026
        import AdventOfCode2027
        import AOCKit
        import ArgumentParser

        @main
        struct AOCCommand {}

        """)
    }

    @Test func `inserting leaves empty lines in the block unindented`() throws {
        let original = source(SourceTextFixture.events)
        let events = try original.array(openedBy: "static let events: [AdventOfCodeEvent] = [")
        let result = original.inserting("first,\n\nsecond,", at: events.insertionPointAtEnd)
        #expect(result.text == """
        struct AOCCommand {
            static let events: [AdventOfCodeEvent] = [
                aoc2025,
                aoc2026,
                first,

                second,
            ]
        }

        """)
    }

    @Test func `inserting into text without a trailing newline`() throws {
        let original = source("a: [\n]")
        let result = try original.inserting(
            "x",
            at: original.array(openedBy: "a: [").insertionPointAtEnd,
        )
        #expect(result.text == "a: [\n    x\n]")
    }

    @Test func `inserting returns a new value and leaves the original unchanged`() throws {
        let original = source(SourceTextFixture.events)
        let events = try original.array(openedBy: "static let events: [AdventOfCodeEvent] = [")
        _ = original.inserting("aoc2027,", at: events.insertionPointAtEnd)
        #expect(original.text == SourceTextFixture.events)
    }

    @Test func `an inserted line is found by the same array`() throws {
        // The shape every step's "already present" check relies on.
        let original = source(SourceTextFixture.events)
        let opening = "static let events: [AdventOfCodeEvent] = ["
        let result = try original.inserting(
            "aoc2027,",
            at: original.array(openedBy: opening).insertionPointAtEnd,
        )
        #expect(try result.array(openedBy: opening).contains(line: "aoc2027,"))
        #expect(try !original.array(openedBy: opening).contains(line: "aoc2027,"))
    }
}

// MARK: - ScaffoldError

struct ScaffoldErrorTests {
    @Test func `error descriptions name the file`() {
        let text = SourceText(SourceTextFixture.package, path: "Package.swift")
        let error = #expect(throws: ScaffoldError.self) {
            try text.array(openedBy: "plugins: [")
        }
        #expect(error?.errorDescription?.contains("Package.swift") == true)
    }
}
