import AOCKit

struct PeacefulParlor: Puzzle {
    static let day = 9

    func part1(input: Input) async throws -> Int {
        var board = Grid(data: input.lines.characters) { Trace(rawValue: $0)! }
        (board, _) = determineTrace(on: board)

        return board.points.sum { point in
            board[point].timeToPrint(at: point)
        }
    }

    func part2(input: Input) async throws -> Int {
        let board = Grid(data: input.lines.characters) { Trace(rawValue: $0)! }
        let targetCycleLength = board.points.count { board[$0] != .obstruction }
        guard let filled = fill(board, findingCycleOfLength: targetCycleLength) else {
            fatalError("No solution found")
        }

        return filled.points.sum { point in
            filled[point].timeToPrint(at: point)
        }
    }

    private func fill(
        _ start: Grid<Trace>,
        findingCycleOfLength targetCycleLength: Int,
        afterChanging changedLocation: Point2D? = nil,
    ) -> Grid<Trace>? {
        let (board, changed) = determineTrace(on: start, afterChanging: changedLocation)
        guard validate(changed, in: board) else { return nil }

        if let cycle = board.findCycle(startingAt: changed) {
            return cycle.count == targetCycleLength ? board : nil
        }

        guard let nextPoint = board.points.first(where: { board[$0] == .unknown }) else {
            fatalError("No unknowns remaining")
        }

        for candidate in candidates(at: nextPoint, in: board) {
            var copy = board
            copy[nextPoint] = candidate
            if let filled = fill(
                copy,
                findingCycleOfLength: targetCycleLength,
                afterChanging: nextPoint,
            ) {
                return filled
            }
        }

        return nil
    }

    private func determineTrace(on board: Grid<Trace>, afterChanging startingTile: Point2D? = nil)
        -> (updated: Grid<Trace>, cellsChanged: Set<Point2D>)
    {
        var board = board
        var cellsToCheck = switch startingTile {
            case let .some(startingTile):
                startingTile.orthogonalNeighbors
                    .filter { board.contains($0) && board[$0] == .unknown }
            case .none:
                board.points.filter { board[$0] == .unknown }
        }
        var cellsChanged = Set<Point2D>()

        while let point = cellsToCheck.popLast() {
            guard board[point] == .unknown else { continue }

            let cannotConnect = point.orthogonalNeighbors.filter {
                board.cannotConnect(from: $0, to: point)
            }
            let mustConnect = point.orthogonalNeighbors.filter {
                board.mustConnect(from: $0, to: point)
            }

            guard cannotConnect.count == 2 || mustConnect.count == 2 else { continue }

            let connections = mustConnect.count == 2
                ? Set(mustConnect.map { point.vector(towards: $0) })
                : Set(cannotConnect.map { point.vector(towards: $0) })
                .symmetricDifference(Vector2D.orthogonalAdjacents)

            guard let trace = Trace.allCases.first(where: { $0.connections == connections }) else {
                fatalError("No matching trace found")
            }

            board[point] = trace
            cellsChanged.insert(point)

            let neighborsToCheck = point.orthogonalNeighbors
                .filter { board.contains($0) && board[$0] == .unknown }
            cellsToCheck.append(contentsOf: neighborsToCheck)
        }

        return (board, cellsChanged)
    }

    private func candidates(at point: Point2D, in board: Grid<Trace>) -> Set<Trace> {
        let mustConnectTo = Set(point.orthogonalNeighbors.filter { board.mustConnect(
            from: $0,
            to: point,
        ) })
        let cannotConnectTo = Set(point.orthogonalNeighbors.filter { board.cannotConnect(
            from: $0,
            to: point,
        ) })
        return Set(Trace.allCases.filter { candidate in
            guard candidate.isTrace else { return false }
            let connections = candidate.connections(from: point)
            return connections.isSuperset(of: mustConnectTo)
                && connections.isDisjoint(with: cannotConnectTo)
        })
    }

    private func validate(_ points: Set<Point2D>, in board: Grid<Trace>) -> Bool {
        let cellsToCheck = points
            .flatMap(\.orthogonalNeighbors)
            .filter { board.contains($0) && board[$0] != .obstruction }

        for point in cellsToCheck {
            // check for a tile with more than two traces pointing into it
            if point.orthogonalNeighbors
                .count(where: { board.mustConnect(from: $0, to: point) }) > 2
            {
                return false
            }
            if point.orthogonalNeighbors
                .count(where: { board.cannotConnect(from: $0, to: point) }) > 2
            {
                return false
            }

            guard board[point].isTrace else { continue }

            if board[point].connections(from: point).contains(where: { neighbor in
                // check for a trace pointing off the edge
                !board.contains(neighbor) ||
                    // check for a trace pointing at an obstruction
                    board[neighbor] == .obstruction ||
                    // check for a trace pointing at another trace that doesn't point back
                    (board[neighbor].isTrace &&
                        !board[neighbor].connections(from: neighbor).contains(point))
            }) {
                return false
            }
        }

        return true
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

    var isTrace: Bool {
        self != .obstruction && self != .unknown
    }

    private static let connections: [Self: Set<Vector2D>] = [
        .obstruction: [],
        .unknown: [],
        .vertical: [-.y, .y],
        .horizontal: [-.x, .x],
        .topLeft: [-.x, -.y],
        .topRight: [.x, -.y],
        .bottomLeft: [-.x, .y],
        .bottomRight: [.x, .y],
    ]

    var connections: Set<Vector2D> {
        Self.connections[self]!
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

private extension Grid<Trace> {
    func findCycle(startingAt cells: Set<Point2D>) -> Set<Point2D>? {
        var visited = Set<Point2D>()

        for start in cells where self[start].isTrace && !visited.contains(start) {
            var current = start,
                previous = self[current].connections(from: current).first!,
                cycle: Set<Point2D> = [start]

            walkConnections: while let next = self[current].connections(from: current)
                .first(where: { $0 != previous })
            {
                guard next != start else { return cycle }
                guard self[next] != .unknown else { break walkConnections }
                cycle.insert(next)
                previous = current
                current = next
            }

            visited.formUnion(cycle)
        }

        return nil
    }

    func cannotConnect(
        from start: Point2D,
        to end: Point2D,
    ) -> Bool {
        guard contains(start) else { return true }
        let trace = self[start]
        guard trace != .unknown else { return false }
        return trace == .obstruction || !trace.connections.contains(start.vector(towards: end))
    }

    func mustConnect(from start: Point2D, to end: Point2D) -> Bool {
        guard contains(start) else { return false }
        let trace = self[start]
        return trace.connections.contains(start.vector(towards: end))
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
