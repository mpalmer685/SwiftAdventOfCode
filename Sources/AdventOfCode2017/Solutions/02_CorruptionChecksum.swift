import AOCKit

struct CorruptionChecksum: Puzzle {
    static let day = 2

    func part1(input: Input) async throws -> Int {
        let data = input.lines.map { line in line.words.integers }

        return data.sum { row in
            guard let max = row.max(), let min = row.min() else {
                fatalError()
            }
            return max - min
        }
    }

    func part2(input: Input) async throws -> Int {
        let data = input.lines.map { line in line.words.integers }

        return data.sum { row in
            let combinations = row.sorted(by: >).combinations(ofCount: 2)
            guard let pair = combinations.first(where: { pair in
                pair[0].isMultiple(of: pair[1])
            }) else {
                fatalError()
            }
            return pair[0] / pair[1]
        }
    }
}
