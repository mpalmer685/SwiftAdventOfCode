import AOCKit

struct SpiralMemory: Puzzle {
    static let day = 3

    func part1(input: Input) async throws -> Int {
        guard let value = input.integer else {
            fatalError("Failed to parse integer from \(input.raw)")
        }

        var memory: [Point2D: Int] = [:]
        var toPlace = 1
        var location = Point2D.zero
        var facing = Vector2D(0, 1)

        while toPlace < value {
            memory[location] = toPlace
            if memory[location + facing.turnedLeft] == nil {
                facing = facing.turnedLeft
            }
            toPlace += 1
            location += facing
        }

        return location.manhattanDistance(to: .zero)
    }

    func part2(input: Input) async throws -> Int {
        guard let value = input.integer else {
            fatalError("Failed to parse integer from \(input.raw)")
        }

        var memory: [Point2D: Int] = [.zero: 1]
        var location = Point2D(1, 0)
        var facing = Vector2D(1, 0)
        var placed = 1

        while placed < value {
            let toPlace = location.neighbors.sum { memory[$0] ?? 0 }
            memory[location] = toPlace
            if memory[location + facing.turnedLeft] == nil {
                facing = facing.turnedLeft
            }
            placed = toPlace
            location += facing
        }

        return placed
    }
}

private extension Vector2D {
    var turnedLeft: Self {
        .init(dy, -dx)
    }
}

extension SpiralMemory: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("1")).expects(part1: 0),
            .given(.raw("12")).expects(part1: 3),
            .given(.raw("23")).expects(part1: 2),
            .given(.raw("1024")).expects(part1: 31),
        ]
    }
}
