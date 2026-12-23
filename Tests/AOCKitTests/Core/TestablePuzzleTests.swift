@testable import AOCKit
import Testing

struct InputSourceTests {
    @Test func `is expressible by string literal`() {
        let expected: InputSource = "test input"
        #expect(expected == .raw("test input"))
    }
}

struct TestablePuzzleTests {
    @Test func `defines an array of test cases`() {
        let puzzle = TestPuzzle()
        #expect(puzzle.testCases.count == 1)
        let testCase = puzzle.testCases[0]
        #expect(testCase.input == "test")
        #expect(testCase.expectedPart1 == 0)
        #expect(testCase.expectedPart2 == 0)
    }

    @Test func `accepts only part 1 expected result`() {
        let puzzle = Part1TestPuzzle()
        #expect(puzzle.testCases[0].expectedPart1 == "part 1 result")
        #expect(puzzle.testCases[0].expectedPart2 == nil)
    }

    @Test func `accepts only part 2 expected result`() {
        let puzzle = Part2TestPuzzle()
        #expect(puzzle.testCases[0].expectedPart1 == nil)
        #expect(puzzle.testCases[0].expectedPart2 == 2)
    }

    @Test func `supports one test case per attribute`() {
        let puzzle = MultipleTestCasePuzzle()
        #expect(puzzle.testCases.count == 3)
    }

    @Test func `supports specifying a config`() {
        let puzzle = TestCaseWithConfigPuzzle()
        #expect(puzzle.testCases.count == 1)
        let testCase = puzzle.testCases[0]
        #expect(testCase.config.width == 3)
        #expect(testCase.config.height == 5)
    }
}

@TestCase("test", part1: 0, part2: 0)
struct TestPuzzle: Puzzle {
    static let day = 1
}

@TestCase("test", part1: "part 1 result")
struct Part1TestPuzzle: Puzzle {
    static let day = 2

    func part1(input: Input) async throws -> String {
        "result"
    }
}

@TestCase("test", part2: 2)
struct Part2TestPuzzle: Puzzle {
    static let day = 3
}

@TestCase(.example(1), part1: 1)
@TestCase(.example(2), part2: 2)
@TestCase(.example, part1: 10, part2: 20)
struct MultipleTestCasePuzzle: Puzzle {
    static let day = 4
}

@TestCase(.example, config: (width: 3, height: 5), part1: 0)
struct TestCaseWithConfigPuzzle: Puzzle {
    static let day = 5

    func part1(input: Input) async throws -> Int {
        try await part1(input: input, (5, 10))
    }

    func part1(input: Input, _: (width: Int, height: Int)) async throws -> Int {
        0
    }

    func part2(input: Input) async throws -> Int {
        try await part2(input: input, (5, 10))
    }

    func part2(input: Input, _: (width: Int, height: Int)) async throws -> Int {
        0
    }
}
