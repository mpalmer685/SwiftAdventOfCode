import AOCKit

struct FulminatingFarmland: Puzzle {
    static let day = 2

    func part1(input: Input) async throws -> Int {
        let waypoints = input.characters.map { Waypoint(rawValue: $0)! }
        return distanceCovered(by: waypoints, startingAt: .red)
    }

    func part2(input: Input) async throws -> Int {
        let waypoints = input.characters.map { Waypoint(rawValue: $0)! }
        let counts = Dictionary(waypoints.map { ($0, 1) }, uniquingKeysWith: +)
        let waypointOrder: [Waypoint] = [.red, .violet, .blue, .green, .yellow, .orange]

        let sequence = waypointOrder.flatMap { waypoint in
            Array(repeating: waypoint, count: counts[waypoint] ?? 0)
        }

        return distanceCovered(by: sequence, startingAt: .red)
    }

    private func distanceCovered(by instructions: [Waypoint], startingAt start: Waypoint) -> Int {
        let steps = ([start] + instructions).adjacentPairs()
        return steps.reduce(0) { distance, step in
            distance + step.0.distance(to: step.1)
        }
    }
}

private enum Waypoint: Character, Comparable {
    case red = "r"
    case orange = "o"
    case yellow = "y"
    case green = "g"
    case blue = "b"
    case violet = "v"

    var index: Int {
        switch self {
            case .red: 0
            case .orange: 1
            case .yellow: 2
            case .green: 3
            case .blue: 4
            case .violet: 5
        }
    }

    func distance(to other: Waypoint) -> Int {
        if self < other {
            other.index - index
        } else {
            6 - (index - other.index)
        }
    }

    static func < (lhs: Waypoint, rhs: Waypoint) -> Bool {
        lhs.index < rhs.index
    }
}

extension FulminatingFarmland: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("obbvb")).expects(part1: 16),
            .given(.raw("roygbv")).expects(part1: 11),
            .given(.raw("vbgyor")).expects(part1: 30),
            .given(.raw("vvvvvv")).expects(part1: 35),

            .given(.raw("rybryb")).expects(part2: 32),
            .given(.raw("vrvbvg")).expects(part2: 33),
            .given(.raw("groovyyoyo")).expects(part2: 55),
            .given(.raw("roygbvroygbvroygbv")).expects(part2: 103),
        ]
    }
}
