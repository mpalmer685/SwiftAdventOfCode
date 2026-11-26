import AOCKit

struct ItHangsInTheBalance: Puzzle {
    static let day = 24

    func part1(input: Input) async throws -> Int {
        bestGrouping(count: 3, from: input.lines.integers.sorted(by: >))
    }

    func part2(input: Input) async throws -> Int {
        bestGrouping(count: 4, from: input.lines.integers.sorted(by: >))
    }

    private func bestGrouping(count: Int, from weights: [Int]) -> Int {
        let totalWeight = weights.sum
        let targetWeight = totalWeight / count
        return candidateGroupings(from: weights, count: count, targetWeight: targetWeight)
            .min(of: \.product)!
    }

    private func candidateGroupings(from weights: [Int], count: Int, targetWeight: Int) -> [[Int]] {
        var result: [[Int]] = []
        var smallestGroupSize = Int.max

        func backtrack(current: [Int], remaining: [Int], currentSum: Int) {
            if currentSum == targetWeight {
                result.append(current)
                smallestGroupSize = min(smallestGroupSize, current.count)
                return
            }
            if currentSum > targetWeight {
                return
            }
            if current.count >= smallestGroupSize {
                return
            }

            for index in remaining.indices {
                var newCurrent = current
                newCurrent.append(remaining[index])
                let newRemaining = Array(remaining.dropFirst(index + 1))
                backtrack(
                    current: newCurrent,
                    remaining: newRemaining,
                    currentSum: currentSum + remaining[index],
                )
            }
        }

        backtrack(current: [], remaining: weights, currentSum: 0)

        return result.filter { $0.count <= smallestGroupSize }
    }

    private func canFormGroups(count: Int, from weights: Set<Int>, targetWeight: Int) -> Bool {
        if count == 0 {
            return weights.isEmpty
        }
        if count == 1 {
            return weights.sum == targetWeight
        }

        func backtrack(current: [Int], remaining: [Int], currentSum: Int) -> Bool {
            if currentSum == targetWeight {
                return canFormGroups(
                    count: count - 1,
                    from: Set(weights).subtracting(current),
                    targetWeight: targetWeight,
                )
            }
            if currentSum > targetWeight {
                return false
            }

            for index in remaining.indices {
                let newRemaining = Array(remaining.dropFirst(index + 1))
                if backtrack(
                    current: current + [remaining[index]],
                    remaining: newRemaining,
                    currentSum: currentSum + remaining[index],
                ) {
                    return true
                }
            }
            return false
        }

        return backtrack(current: [], remaining: weights.sorted(by: >), currentSum: 0)
    }
}

extension ItHangsInTheBalance: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("""
            1
            2
            3
            4
            5
            7
            8
            9
            10
            11
            """)).expects(part1: 99, part2: 44),
        ]
    }
}
