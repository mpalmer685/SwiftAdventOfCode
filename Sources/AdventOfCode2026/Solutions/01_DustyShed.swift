import AOCKit

struct DustyShed: Puzzle {
    static let day = 1

    func part1(input: Input) async throws -> Int {
        countItems(in: input.lines.integers).sorted(using: \.value).reversed().prefix(3)
            .product(of: \.key)
    }

    func part2(input: Input) async throws -> Int {
        countItems(in: input.lines.integers).sorted(using: \.value).prefix(3).product(of: \.key)
    }

    private func countItems<T: Hashable>(in array: [T]) -> [T: Int] {
        .init(array.map { ($0, 1) }, uniquingKeysWith: +)
    }
}

extension DustyShed: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.example).expects(part1: 186_276, part2: 193_050),
        ]
    }
}
