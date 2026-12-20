import AOCKit

struct DiskDefragmentation: Puzzle {
    static let day = 14

    func part1(input: Input) async throws -> Int {
        Defragmenter(key: input.raw).usedCount
    }

    func part2(input: Input) async throws -> Int {
        Defragmenter(key: input.raw).regionCount
    }
}

private struct Defragmenter {
    private let grid: Grid<Bool>

    init(key: String) {
        let hashes = (0 ..< 128).map { row in
            let input = "\(key)-\(row)"
            return KnotHasher.hash(input).bits
        }
        grid = Grid(hashes)
    }

    var usedCount: Int {
        grid.points.count { p in grid[p] }
    }

    var regionCount: Int {
        var allPoints = Set(grid.points.filter { grid[$0] })

        var count = 0
        while let start = allPoints.first {
            count += 1
            let pointsInGroup = nodesAccessible(from: start).keys
            allPoints.subtract(pointsInGroup)
        }

        return count
    }
}

extension Defragmenter: Graph {
    func neighbors(of point: Point2D) -> [Point2D] {
        point.orthogonalNeighbors.filter { grid[safe: $0] == true }
    }
}

extension DiskDefragmentation: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("flqrgnkx")).expects(part1: 8108, part2: 1242),
        ]
    }
}
