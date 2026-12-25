import AOCKit

@TestCase(.example, part1: "ABCDEF", part2: 38)
struct SeriesOfTubes: Puzzle {
    static let day = 19

    func part1(input: Input) async throws -> String {
        try DiagramPathfinder(diagram: parseDiagram(from: input))
            .pathFromStart()
            .compactMap { tile in
                if case let .marker(c) = tile {
                    return String(c)
                }
                return nil
            }
            .joined()
    }

    func part2(input: Input) async throws -> Int {
        try DiagramPathfinder(diagram: parseDiagram(from: input))
            .pathFromStart()
            .count
    }

    private func parseDiagram(from input: Input) throws -> Grid<Tile> {
        let cells = try input.parseLines {
            Many { Tile.parser() }
        }
        return Grid(cells)
    }
}

private struct DiagramPathfinder: Graph {
    let diagram: Grid<Tile>

    func pathFromStart() -> [Tile] {
        shortestPath(from: start, until: { !diagram[$0.position].isPath })
            .map { diagram[$0.position] }
    }

    func neighbors(of node: State) -> [State] {
        if diagram[node.position] == .corner {
            guard let next = node.position.orthogonalNeighbors.first(where: { neighbor in
                diagram.contains(neighbor) && diagram[neighbor].isPath && neighbor
                    .vector(towards: node.position) != node.direction
            }) else {
                fatalError()
            }
            return [node.moved(to: next)]
        }

        return [node.moved()]
    }

    var start: State {
        guard let xStart = (0 ..< diagram.width).first(where: { diagram[$0, 0].isPath }) else {
            fatalError("Unable to find start position")
        }
        return State(position: .init(x: xStart, y: 0), direction: .y)
    }

    struct State: Hashable {
        let position: Point2D
        let direction: Vector2D

        func moved(to nextPosition: Point2D) -> Self {
            .init(position: nextPosition, direction: position.vector(towards: nextPosition))
        }

        func moved() -> Self {
            .init(position: position + direction, direction: direction)
        }
    }
}

private enum Tile: Equatable {
    case empty
    case vertical
    case horizontal
    case corner
    case marker(Character)

    static func parser() -> some Parser<Substring, Self> {
        OneOf {
            " ".map { .empty }
            "|".map { .vertical }
            "-".map { .horizontal }
            "+".map { .corner }
            First().filter(\.isLetter).map { .marker($0) }
        }
    }

    var isPath: Bool {
        self != .empty
    }
}
