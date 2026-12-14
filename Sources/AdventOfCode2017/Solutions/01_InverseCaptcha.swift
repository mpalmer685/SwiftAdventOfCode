import AOCKit

struct InverseCaptcha: Puzzle {
    static let day = 1

    func part1(input: Input) async throws -> Int {
        let digits = input.digits
        let pairs = digits.adjacentPairs() + [(digits.first!, digits.last!)]
        return pairs.sum { first, second in
            first == second ? first : 0
        }
    }

    func part2(input: Input) async throws -> Int {
        let digits = input.digits
        let rotated = digits.rotated(toStartAt: digits.count / 2)
        let pairs = zip(digits, rotated)
        return pairs.sum { first, second in
            first == second ? first : 0
        }
    }
}

private extension MutableCollection where Self: BidirectionalCollection {
    func rotated(toStartAt newStart: Index) -> Self {
        var copy = self
        copy.rotate(toStartAt: newStart)
        return copy
    }
}

extension InverseCaptcha: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("1122")).expects(part1: 3),
            .given(.raw("1111")).expects(part1: 4),
            .given(.raw("1234")).expects(part1: 0),
            .given(.raw("91212129")).expects(part1: 9),

            .given(.raw("1212")).expects(part2: 6),
            .given(.raw("1221")).expects(part2: 0),
            .given(.raw("123425")).expects(part2: 4),
            .given(.raw("123123")).expects(part2: 12),
            .given(.raw("12131415")).expects(part2: 4),
        ]
    }
}
