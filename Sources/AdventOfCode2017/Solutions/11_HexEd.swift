import AOCKit

struct HexEd: Puzzle {
    static let day = 11

    func part1(input: Input) async throws -> Int {
        input.csvWords.raw
            .map { HexVector.from($0) }
            .reduce(HexPoint.zero, +)
            .manhattanDistance(to: .zero)
    }

    func part2(input: Input) async throws -> Int {
        input.csvWords.raw
            .map { HexVector.from($0) }
            .reduce((location: HexPoint.zero, maxDistance: 0)) { acc, vector in
                let next = acc.location + vector
                let distance = next.manhattanDistance(to: .zero)
                return (next, max(acc.maxDistance, distance))
            }
            .maxDistance
    }
}

private struct HexPoint {
    let q: Int
    let r: Int
    let s: Int

    static let zero = Self(q: 0, r: 0, s: 0)

    static func + (lhs: Self, rhs: HexVector) -> Self {
        Self(q: lhs.q + rhs.dq, r: lhs.r + rhs.dr, s: lhs.s + rhs.ds)
    }

    func manhattanDistance(to other: Self) -> Int {
        (abs(q - other.q) + abs(r - other.r) + abs(s - other.s)) / 2
    }
}

private struct HexVector {
    let dq: Int
    let dr: Int
    let ds: Int

    static func from(_ str: String) -> Self {
        switch str {
            case "n": .init(0, 1, -1)
            case "ne": .init(1, 0, -1)
            case "se": .init(1, -1, 0)
            case "s": .init(0, -1, 1)
            case "sw": .init(-1, 0, 1)
            case "nw": .init(-1, 1, 0)
            default: fatalError(str)
        }
    }

    private init(_ dq: Int, _ dr: Int, _ ds: Int) {
        self.dq = dq
        self.dr = dr
        self.ds = ds
    }
}

extension HexEd: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("ne,ne,ne")).expects(part1: 3),
            .given(.raw("ne,ne,sw,sw")).expects(part1: 0),
            .given(.raw("ne,ne,s,s")).expects(part1: 2),
            .given(.raw("se,sw,se,sw,sw")).expects(part1: 3),
        ]
    }
}
