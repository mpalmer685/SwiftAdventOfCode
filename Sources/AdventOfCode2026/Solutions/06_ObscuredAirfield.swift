import AOCKit

struct ObscuredAirfield: Puzzle {
    static let day = 6

    private typealias Connections = [Int: Set<Int>]

    func part1(input: Input) async throws -> Int {
        let connections = parseConnections(from: input)
        let size = Int(sqrt(Double(connections.count)))
        let grid = buildGrid(from: connections)

        return grid[size / 2, size / 2]
    }

    func part2(input: Input) async throws -> String {
        typealias Transform = (Point2D) -> Point2D
        let transforms: [Transform] = [
            { Point2D($0.x, $0.y) },
            { Point2D(-$0.x, $0.y) },
            { Point2D($0.x, -$0.y) },
            { Point2D(-$0.x, -$0.y) },
            { Point2D($0.y, $0.x) },
            { Point2D(-$0.y, $0.x) },
            { Point2D($0.y, -$0.x) },
            { Point2D(-$0.y, -$0.x) },
        ]
        let p1Expected = Point2D(x: 47, y: 30)
        let p2Expected = Point2D(x: 29, y: 59)
        let p3Expected = Point2D(x: 56, y: 35)
        let expected = [
            p1Expected - p2Expected,
            p1Expected - p3Expected,
            p2Expected - p3Expected,
        ]

        let connections = parseConnections(from: input)
        let grid = buildGrid(from: connections)

        guard let p1 = grid.location(of: 1),
              let p2 = grid.location(of: 2),
              let p3 = grid.location(of: 3),
              let p2026 = grid.location(of: 2026)
        else {
            fatalError("Could not find required nodes")
        }

        let actual = [
            p1 - p2,
            p1 - p3,
            p2 - p3,
        ]

        func matchesExpected(_ transform: Transform) -> Bool {
            let transformed = actual.map(transform)
            return transformed == expected
        }

        guard let transform = transforms.first(where: matchesExpected) else {
            fatalError("Couldn't find correct transform")
        }

        let translate = p1Expected - transform(p1)
        let location = transform(p2026) + translate

        return "\(location.x),\(location.y)"
    }

    private func buildGrid(from connections: Connections) -> Grid<Int> {
        let size = Int(sqrt(Double(connections.count)))
        var rows = [topRow(from: connections)]
        guard rows[0].count == size else {
            fatalError("Got a wrong sized row")
        }
        while rows.count < size {
            rows.append(nextRow(below: rows, from: connections))
        }

        return Grid(rows)
    }

    private func topRow(from connections: Connections) -> [Int] {
        guard let start = connections.first(where: { $0.value.count == 2 })?.key else {
            fatalError("Couldn't find a corner node")
        }

        var row = [start]
        var next = start

        func isOpenEdgeNode(_ node: Int) -> Bool {
            guard let neighbors = connections[node] else {
                return false
            }
            return (2 ... 3).contains(neighbors.count) && !row.contains(node)
        }

        repeat {
            guard let neighbors = connections[next],
                  let node = neighbors.first(where: isOpenEdgeNode)
            else {
                fatalError("Couldn't find next neighbor")
            }
            next = node
            row.append(next)
        } while connections[next]?.count == 3

        return row
    }

    private func nextRow(below rows: [[Int]], from connections: Connections) -> [Int] {
        let placedNodes = Set(rows.flattened)
        guard let previousRow = rows.last,
              let neighbors = connections[previousRow[0]],
              let start = neighbors.first(where: { !placedNodes.contains($0) })
        else {
            fatalError("Couldn't find start of next row")
        }

        var row = [start]
        var next = start

        func isNextNode(_ node: Int) -> Bool {
            guard let neighbors = connections[node] else {
                return false
            }
            let nodeAbove = previousRow[row.count]
            return neighbors.contains(nodeAbove) && !placedNodes.contains(node)
        }

        while row.count < previousRow.count {
            guard let neighbors = connections[next],
                  let node = neighbors.first(where: isNextNode)
            else {
                fatalError("Couldn't find next node in row")
            }
            next = node
            row.append(next)
        }

        return row
    }

    private func parseConnections(from input: Input) -> Connections {
        let connectionPattern = Parse(input: Substring.self) {
            Int.parser()
            "-"
            Many {
                Int.parser()
            } separator: {
                ","
            }
        }

        return input.lines.raw.reduce(into: [:]) { connections, line in
            guard let (node, connectedNodes) = try? connectionPattern.parse(line) else {
                fatalError("Failed to parse line: \(line)")
            }
            connections[node, default: []].formUnion(connectedNodes)
            for connectedNode in connectedNodes {
                connections[connectedNode, default: []].insert(node)
            }
        }
    }
}

extension ObscuredAirfield: TestablePuzzle {
    var testCases: [TestCase<Int, String>] {
        [
            .given(.example).expects(part1: 6),
        ]
    }
}
