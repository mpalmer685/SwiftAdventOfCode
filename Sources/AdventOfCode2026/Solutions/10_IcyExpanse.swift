import AOCKit

struct IcyExpanse: Puzzle {
    static let day = 10

    func part1(input: Input) async throws -> Int {
        let regions = input.lines
            .split(whereSeparator: \.isEmpty)
            .map(Region.init)

        return regions.product { $0.instructionsToMoveAllToShelters(mode: .single) }
    }

    func part2(input: Input) async throws -> Int {
        let regions = input.lines
            .split(whereSeparator: \.isEmpty)
            .map(Region.init)

        return regions.product { $0.instructionsToMoveAllToShelters(mode: .broadcast) }
    }
}

private struct Region {
    private let map: Grid<Tile>
    private let starts: Set<Point2D>

    init(_ lines: ArraySlice<Line>) {
        var grid = Grid(data: lines.characters) { Tile(rawValue: $0)! }
        var robots: Set<Point2D> = []

        for point in grid.points where grid[point] == .robot {
            robots.insert(point)
            grid[point] = .path
        }

        map = grid
        starts = robots
    }

    func instructionsToMoveAllToShelters(mode: InstructionMode) -> Int {
        switch mode {
            case .single:
                let pathfinder = InstructionModePathfinder(map: map)
                let paths = starts.map { start in
                    pathfinder.fewestInstructionsToShelter(from: start)
                }
                return paths.sum(of: \.count)
            case .broadcast:
                let pathfinder = BroadcastModePathfinder(map: map)
                let path = pathfinder.fewestInstructionsToShelter(from: Array(starts))
                return path.count
        }
    }

    enum InstructionMode {
        case single, broadcast
    }

    enum Tile: Character {
        case path = "."
        case robot = "@"
        case wall = "#"
        case shelter = "S"
    }
}

private struct InstructionModePathfinder: Graph {
    let map: Grid<Region.Tile>

    func fewestInstructionsToShelter(from start: Point2D) -> [Point2D] {
        shortestPath(from: start) { map[$0] == .shelter }
    }

    func neighbors(of point: Point2D) -> [Point2D] {
        point.orthogonalNeighbors.filter { map.contains($0) && map[$0] != .wall }
    }
}

private struct BroadcastModePathfinder: Graph {
    let map: Grid<Region.Tile>

    func fewestInstructionsToShelter(from starts: [Point2D]) -> [[Point2D]] {
        let pathfinder = InstructionModePathfinder(map: map)
        let shelters = starts.map { start in
            let path = pathfinder.shortestPath(from: start, until: { map[$0] == .shelter })
            guard let end = path.last else { fatalError("No path found") }
            return end
        }
        let distances = shelters.map { shelter in
            pathfinder.nodesAccessible(from: shelter)
        }

        return shortestPath(
            from: starts,
            until: { $0.allSatisfy { map[$0] == .shelter } },
            estimateRemainingCost: { points in
                points.indices.max(of: { index in
                    let current = points[index]
                    let distancesToShelter = distances[index]
                    guard let stepsRemaining = distancesToShelter[current] else {
                        fatalError("Did not compute distance for \(current)")
                    }
                    return stepsRemaining
                })!
            },
        )
    }

    func neighbors(of points: [Point2D]) -> [[Point2D]] {
        Vector2D.orthogonalAdjacents.map { offset in
            points.map { start in
                let next = start + offset
                guard map.contains(next), map[next] != .wall else {
                    return start
                }
                return next
            }
        }
    }
}

extension IcyExpanse: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.example).expects(part1: 48384, part2: 21 * 16 * 34),
        ]
    }
}
