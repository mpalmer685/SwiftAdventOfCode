import AOCKit

struct MemoryReallocation: Puzzle {
    static let day = 6

    func part1(input: Input) async throws -> Int {
        var memory = Memory(banks: input.words.integers)
        var seen = Set([memory])
        var cycles = 0
        while true {
            cycles += 1
            memory.redistribute()

            guard seen.insert(memory).inserted else {
                return cycles
            }
        }
    }

    func part2(input: Input) async throws -> Int {
        var memory = Memory(banks: input.words.integers)
        var seen = [memory: 0]
        while true {
            memory.redistribute()

            if let seenAt = seen[memory] {
                return seen.count - seenAt
            } else {
                seen[memory] = seen.count
            }
        }
    }
}

private struct Memory: Hashable {
    var banks: [Int]

    mutating func redistribute() {
        guard let max = banks.max(), let index = banks.firstIndex(of: max) else {
            fatalError()
        }
        banks[index] = 0
        let (added, remainder) = max.quotientAndRemainder(dividingBy: banks.count)

        for i in banks.indices {
            let toAdd = (i + banks.count - index - 1) % banks.count < remainder
                ? added + 1
                : added
            banks[i] += toAdd
        }
    }
}

extension MemoryReallocation: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("0\t2\t7\t0")).expects(part1: 5, part2: 4),
        ]
    }
}
