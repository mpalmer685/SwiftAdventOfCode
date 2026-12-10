import AOCKit

struct PeacefulParlor: Puzzle {
    static let day = 9

    func part1(input: Input) async throws -> Int {
        var board = Grid(data: input.lines.characters) { Trace(rawValue: $0)! }

        while true {
            let determinable = board.points
                .map { point in
                    guard board[point] == .unknown else { return (point, [Point2D](), [Point2D]()) }
                    return (
                        point,
                        point.orthogonalNeighbors
                            .filter { cannotConnect(from: $0, to: point, in: board) },
                        point.orthogonalNeighbors
                            .filter { mustConnect(from: $0, to: point, in: board) },
                    )
                }
                .filter { _, cannotConnect, mustConnect in
                    cannotConnect.count == 2 || mustConnect.count == 2
                }

            if determinable.isEmpty { break }

            for (point, cannotConnect, mustConnect) in determinable {
                let connections = mustConnect.count == 2
                    ? Set(mustConnect.map { point.vector(towards: $0) })
                    : Set(cannotConnect.map { point.vector(towards: $0) })
                    .symmetricDifference(Vector2D.orthogonalAdjacents)

                guard let trace = Trace.allCases
                    .first(where: { $0.connections == connections })
                else {
                    fatalError("No matching trace found")
                }

                board[point] = trace
            }
        }

        return board.points.sum { point in
            board[point].timeToPrint(at: point)
        }
    }

    private func cannotConnect(
        from start: Point2D,
        to end: Point2D,
        in board: Grid<Trace>,
    ) -> Bool {
        guard board.contains(start) else { return true }
        let trace = board[start]
        guard trace != .unknown else { return false }
        return trace == .obstruction || !trace.connections(from: start).contains(end)
    }

    private func mustConnect(from start: Point2D, to end: Point2D, in board: Grid<Trace>) -> Bool {
        guard board.contains(start) else { return false }
        let trace = board[start]
        return trace.connections(from: start).contains(end)
    }
}

private enum Trace: Character, CaseIterable {
    case obstruction = "#"
    case unknown = "."
    case vertical = "|"
    case horizontal = "-"
    case topLeft = "J"
    case topRight = "L"
    case bottomLeft = "7"
    case bottomRight = "F"

    var connections: Set<Vector2D> {
        switch self {
            case .obstruction, .unknown: []
            case .vertical: [-.y, .y]
            case .horizontal: [-.x, .x]
            case .topLeft: [-.x, -.y]
            case .topRight: [.x, -.y]
            case .bottomLeft: [-.x, .y]
            case .bottomRight: [.x, .y]
        }
    }

    func connections(from point: Point2D) -> Set<Point2D> {
        Set(connections.map { point + $0 })
    }

    var basePrintTime: Int {
        switch self {
            case .obstruction, .unknown: 0
            case .vertical: 2
            case .horizontal: 3
            case .bottomRight: 5
            case .bottomLeft: 7
            case .topRight: 11
            case .topLeft: 13
        }
    }

    func timeToPrint(at point: Point2D) -> Int {
        let positionFactor = (1 + point.y) + 1000 * point.x
        return basePrintTime * positionFactor
    }
}

extension PeacefulParlor: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.example(1)).expects(part1: 290_521, part2: 662_985),
            .given(.example(2)).expects(part1: 50104),
            .given(.example(3)).expects(part1: 1_853_455, part2: 2_663_193),
        ]
    }
}
