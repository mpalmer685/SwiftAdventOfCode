import AOCKit

struct KnotHash: Puzzle {
    static let day = 10

    func part1(input: Input) async throws -> Int {
        try await part1(input: input, 256)
    }

    func part1(input: Input, _ listSize: Int) async throws -> Int {
        var hasher = KnotHasher(listSize: listSize)
        hasher.hash(using: input.csvWords.integers)
        return hasher.check
    }

    func part2(input: Input) async throws -> String {
        try await part2(input: input, 256)
    }

    func part2(input: Input, _ listSize: Int) async throws -> String {
        let lengths = input.characters.map { c in
            Int(c.asciiValue!)
        } + [17, 31, 73, 47, 23]
        var hasher = KnotHasher(listSize: listSize)
        for _ in 0 ..< 64 {
            hasher.hash(using: lengths)
        }
        return hasher.result.denseHash
    }
}

struct KnotHasher {
    private var list: [Int]
    private var current: Int
    private var skipSize: Int

    struct HashResult {
        private let list: [Int]

        init(list: [Int]) {
            self.list = list
        }

        var denseHash: String {
            list
                .chunks(ofCount: 16)
                .map { block in block.reduce(0, ^) }
                .map { String(format: "%02X", $0).lowercased() }
                .joined()
        }

        var bits: [Bool] {
            list
                .chunks(ofCount: 16)
                .map { block in block.reduce(0, ^) }
                .flatMap { i in
                    String(i, radix: 2)
                        .padded(toLength: 8, withPad: "0", padding: .left)
                        .map { $0 == "1" }
                }
        }
    }

    static func hash(_ input: String) -> HashResult {
        let lengths = input.map { c in
            Int(c.asciiValue!)
        } + [17, 31, 73, 47, 23]
        var hasher = KnotHasher(listSize: 256)
        for _ in 0 ..< 64 {
            hasher.hash(using: lengths)
        }

        return HashResult(list: hasher.list)
    }

    init(listSize: Int) {
        list = Array(0 ..< listSize)
        current = 0
        skipSize = 0
    }

    var result: HashResult { .init(list: list) }

    var check: Int {
        list[0] * list[1]
    }

    mutating func hash(using lengths: [Int]) {
        for length in lengths {
            var slice = Array((list + list)[current ..< current + length])
            slice.reverse()
            for (index, element) in slice.enumerated() {
                let listIndex = (current + index) % list.count
                list[listIndex] = element
            }
            current = (current + length + skipSize) % list.count
            skipSize += 1
        }
    }
}

extension KnotHash: TestablePuzzleWithConfig {
    var testCases: [TestCaseWithConfig<Int, String, Int>] {
        [
            .given(.raw("3,4,1,5"), config: 5).expects(part1: 12),

            .given(.raw(""), config: 256).expects(part2: "a2582a3a0e66e6e86e3812dcb672a272"),
            .given(.raw("AoC 2017"), config: 256)
                .expects(part2: "33efeb34ea91902bb2f59c9920caa6cd"),
            .given(.raw("1,2,3"), config: 256).expects(part2: "3efbe78a8d82f29979031a4aa0b16a9d"),
            .given(.raw("1,2,4"), config: 256).expects(part2: "63960835bcdc130f0b66d7ff4f6a5a8e"),
        ]
    }
}
