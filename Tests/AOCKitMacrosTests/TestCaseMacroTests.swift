@testable import AOCKitMacros
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

struct SingleTestCaseTests {
    @Test func `string input with both parts`() {
        expectExpansion(
            of: """
            @TestCase("test input", part1: 0, part2: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzle {
                var testCases: [TestCase<Part1Result, Part2Result>] {
                    [
                        .given("test input").expects(part1: 0, part2: 0),
                    ]
                }
            }
            """,
        )
    }

    @Test func `example input with both parts`() {
        expectExpansion(
            of: """
            @TestCase(.example, part1: 0, part2: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzle {
                var testCases: [TestCase<Part1Result, Part2Result>] {
                    [
                        .given(.example).expects(part1: 0, part2: 0),
                    ]
                }
            }
            """,
        )
    }

    @Test func `multiline string input with both parts`() {
        expectExpansion(
            of: #"""
            @TestCase(
                """
                multiline
                input
                """,
                part1: 0,
                part2: 0
            )
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """#,
            is: #"""
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzle {
                var testCases: [TestCase<Part1Result, Part2Result>] {
                    [
                        .given("""
                multiline
                input
                """).expects(part1: 0, part2: 0),
                    ]
                }
            }
            """#,
        )
    }

    @Test func `call expression input with both parts`() {
        expectExpansion(
            of: """
            @TestCase(.raw(makeInput()), part1: 0, part2: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzle {
                var testCases: [TestCase<Part1Result, Part2Result>] {
                    [
                        .given(.raw(makeInput())).expects(part1: 0, part2: 0),
                    ]
                }
            }
            """,
        )
    }
}

struct SinglePartTestCaseTests {
    @Test func `part 1 only`() {
        expectExpansion(
            of: """
            @TestCase("test input", part1: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzle {
                var testCases: [TestCase<Part1Result, Part2Result>] {
                    [
                        .given("test input").expects(part1: 0),
                    ]
                }
            }
            """,
        )
    }

    @Test func `part 2 only`() {
        expectExpansion(
            of: """
            @TestCase("test input", part2: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzle {
                var testCases: [TestCase<Part1Result, Part2Result>] {
                    [
                        .given("test input").expects(part2: 0),
                    ]
                }
            }
            """,
        )
    }
}

struct MultipleTestCaseTests {
    @Test func `expands multiple test cases`() {
        expectExpansion(
            of: """
            @TestCase(.example("1"), part1: 1, part2: 2)
            @TestCase("test input", part2: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzle {
                var testCases: [TestCase<Part1Result, Part2Result>] {
                    [
                        .given(.example("1")).expects(part1: 1, part2: 2),
                        .given("test input").expects(part2: 0),
                    ]
                }
            }
            """,
        )
    }

    @Test func `preserves comments between attributes`() {
        expectExpansion(
            of: """
            @TestCase(.example("1"), part1: 1, part2: 2)
            // test puzzle
            @TestCase("test input", part2: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            // test puzzle
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzle {
                var testCases: [TestCase<Part1Result, Part2Result>] {
                    [
                        .given(.example("1")).expects(part1: 1, part2: 2),
                        .given("test input").expects(part2: 0),
                    ]
                }
            }
            """,
        )
    }

    @Test func `expands two identical attributes to a single extension`() {
        expectExpansion(
            of: """
            @TestCase(.example, part1: 1, part2: 2)
            @TestCase(.example, part1: 1, part2: 2)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzle {
                var testCases: [TestCase<Part1Result, Part2Result>] {
                    [
                        .given(.example).expects(part1: 1, part2: 2),
                        .given(.example).expects(part1: 1, part2: 2),
                    ]
                }
            }
            """,
        )
    }
}

struct TestCaseWithConfigTests {
    @Test func `accepts a single value config`() {
        expectExpansion(
            of: """
            @TestCase("test input", config: 5, part1: 0, part2: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzleWithConfig {
                var testCases: [TestCaseWithConfig<Part1Result, Part2Result, Config>] {
                    [
                        .given("test input", config: 5).expects(part1: 0, part2: 0),
                    ]
                }
            }
            """,
        )
    }

    @Test func `accepts a tuple as a config`() {
        expectExpansion(
            of: """
            @TestCase("test input", config: (width: 5, height: 10), part1: 0, part2: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }

            extension TestPuzzle: TestablePuzzleWithConfig {
                var testCases: [TestCaseWithConfig<Part1Result, Part2Result, Config>] {
                    [
                        .given("test input", config: (width: 5, height: 10)).expects(part1: 0, part2: 0),
                    ]
                }
            }
            """,
        )
    }

    @Test func `warns when attributes with and without config are mixed`() {
        expectExpansion(
            of: """
            @TestCase("test input", config: 5, part1: 0, part2: 0)
            @TestCase("test input", part1: 0, part2: 0)
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            is: """
            struct TestPuzzle: Puzzle {
                static let day = 1
            }
            """,
            diagnostics: [
                DiagnosticSpec(
                    message: "@TestCase needs a config because another @TestCase on this struct has one",
                    line: 2,
                    column: 1,
                ),
            ],
        )
    }
}

private func expectExpansion(
    of source: String,
    is expected: String,
    diagnostics: [DiagnosticSpec] = [],
    sourceLocation: SourceLocation = #_sourceLocation,
) {
    assertMacroExpansion(
        source,
        expandedSource: expected,
        diagnostics: diagnostics,
        macroSpecs: [
            "TestCase": MacroSpec(
                type: TestCaseMacro.self,
                conformances: ["TestablePuzzle"],
            ),
        ],
        failureHandler: { failure in
            Issue.record("\(failure.message)", sourceLocation: sourceLocation)
        },
    )
}
