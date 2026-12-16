import AOCKit

struct MazeOfTwistyTrampolines: Puzzle {
    static let day = 5

    func part1(input: Input) async throws -> Int {
        countSteps(toExit: input.lines.integers) { $0 + 1 }
    }

    func part2(input: Input) async throws -> Int {
        countSteps(toExit: input.lines.integers) { $0 < 3 ? $0 + 1 : $0 - 1 }
    }

    private func countSteps(toExit offsets: [Int], updateStepSize: (Int) -> Int) -> Int {
        var offsets = offsets
        var index = 0
        var steps = 0
        while offsets.indices.contains(index) {
            let stepSize = offsets[index]
            offsets[index] = updateStepSize(offsets[index])
            index += stepSize
            steps += 1
        }
        return steps
    }
}

extension MazeOfTwistyTrampolines: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.example).expects(part1: 5, part2: 10),
        ]
    }
}
