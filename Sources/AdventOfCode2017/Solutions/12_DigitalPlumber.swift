import AOCKit

struct DigitalPlumber: Puzzle {
    static let day = 12

    func part1(input: Input) async throws -> Int {
        try Pathfinder(connections: parseConnections(from: input))
            .nodesAccessible(from: 0).count
    }

    func part2(input: Input) async throws -> Int {
        let connections = try parseConnections(from: input)
        let pathfinder = Pathfinder(connections: connections)

        var nodesToVisit = Set(connections.keys)
        var groupCount = 0
        while let start = nodesToVisit.first {
            let nodes = pathfinder.nodesAccessible(from: start).keys
            groupCount += 1
            nodesToVisit.subtract(nodes)
        }

        return groupCount
    }

    private func parseConnections(from input: Input) throws -> [Int: [Int]] {
        let pairs = try input.parseLines {
            Int.parser()
            " <-> "
            Many { Int.parser() } separator: { ", " }
        }

        return .init(uniqueKeysWithValues: pairs)
    }
}

private struct Pathfinder: Graph {
    let connections: [Int: [Int]]

    func neighbors(of node: Int) -> [Int] {
        connections[node]!
    }
}

extension DigitalPlumber: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.example).expects(part1: 6, part2: 2),
        ]
    }
}
