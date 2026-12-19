import AOCKit

struct PacketScanners: Puzzle {
    static let day = 13

    func part1(input: Input) async throws -> Int {
        try parseScanners(from: input)
            .filter { $0.position(at: 0) == 0 }
            .sum(of: \.severity)
    }

    func part2(input: Input) async throws -> Int {
        let scanners = try parseScanners(from: input)
        let max = lcm(of: scanners.map { 2 * ($0.range - 1) })

        for delay in 0 ..< max where !scanners.contains(where: { $0.position(at: delay) == 0 }) {
            return delay
        }

        fatalError("No solution found")
    }

    private func parseScanners(from input: Input) throws -> [Scanner] {
        try input.parseLines {
            Int.parser()
            ": "
            Int.parser()
        }.map(Scanner.init(depth:range:))
    }
}

private struct Scanner {
    let depth: Int
    let range: Int

    var severity: Int { depth * range }

    func position(at time: Int) -> Int {
        (time + depth) % (2 * (range - 1))
    }
}

extension PacketScanners: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.example).expects(part1: 24, part2: 10),
        ]
    }
}
