import AOCKit

struct FoggyForest: Puzzle {
    static let day = 3

    func part1(input: Input) async throws -> Int {
        let grid = Grid(data: input.lines.characters) { $0 == "#" }

        var count = 0
        for point in grid.points where grid[point] && grid.contains(point + Vector2D(1, 1)) {
            let maxOffset = min(grid.width - point.x - 1, grid.height - point.y - 1)
            for offset in 1 ... maxOffset where grid.containsSquare(
                withCornerAt: point,
                edge: Vector2D(offset, 0),
            ) {
                count += 1
            }
        }
        return count
    }

    func part2(input: Input) async throws -> Int {
        let grid = Grid(data: input.lines.characters) { $0 == "#" }

        var squares: Set<Set<Point2D>> = []
        for point in grid.points where grid[point] {
            let dxMax = max(1, grid.width - point.x - 1)
            let dyMax = max(1, grid.height - point.y - 1)
            for dx in 0 ... dxMax {
                for dy in 0 ... dyMax {
                    guard let points = grid.findSquare(
                        withCornerAt: point,
                        edge: Vector2D(dx, dy),
                    ) else {
                        continue
                    }
                    squares.insert(points)
                }
            }
        }
        return squares.count
    }
}

private extension Grid<Bool> {
    func containsSquare(withCornerAt point: Point2D, edge: Vector2D) -> Bool {
        findSquare(withCornerAt: point, edge: edge) != nil
    }

    func findSquare(withCornerAt point: Point2D, edge: Vector2D) -> Set<Point2D>? {
        guard edge.isNotZero else {
            // print("Edge is zero, cannot form a square")
            return nil
        }

        let secondCorner = point + edge
        let thirdCorner = point + edge.rotated()
        let fourthCorner = secondCorner + edge.rotated()
        // print(
        //     "Checking square with corners: \(point), \(secondCorner), \(thirdCorner),
        //     \(fourthCorner)",
        // )
        guard contains(point), contains(secondCorner), contains(thirdCorner),
              contains(fourthCorner)
        else {
            // print("One or more corners are out of bounds")
            return nil
        }
        // print(
        //     "All corners are within bounds. Checking if all corners are filled: \(self[point]),
        //     \(self[secondCorner]), \(self[thirdCorner]), \(self[fourthCorner])",
        // )
        guard self[point], self[secondCorner], self[thirdCorner], self[fourthCorner] else {
            // print("One or more corners are not filled")
            return nil
        }
        return [point, secondCorner, thirdCorner, fourthCorner]
    }
}

private extension Vector2D {
    func rotated() -> Self {
        Vector2D(-dy, dx)
    }
}

extension FoggyForest: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("""
            #...#
            .....
            .....
            .....
            #...#
            """)).expects(part1: 1, part2: 1),
            .given(.raw("""
            .#...
            ....#
            .....
            #....
            ...#.
            """)).expects(part2: 1),
            .given(.raw("""
            #######
            #######
            #######
            #######
            #######
            #######
            #######
            """)).expects(part2: 196),
        ]
    }
}
