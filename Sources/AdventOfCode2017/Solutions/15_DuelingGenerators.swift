import AOCKit

struct DuelingGenerators: Puzzle {
    static let day = 15

    func part1(input: Input) async throws -> Int {
        let (seedA, seedB) = parseSeeds(from: input)
        var generatorA = Generator(seed: seedA, factor: 16807)
        var generatorB = Generator(seed: seedB, factor: 48271)

        var count = 0
        for _ in 0 ..< 40_000_000 {
            let a = generatorA.nextValue()
            let b = generatorB.nextValue()

            if Judge.accepts(a, b) {
                count += 1
            }
        }

        return count
    }

    func part2(input: Input) async throws -> Int {
        let (seedA, seedB) = parseSeeds(from: input)
        var generatorA = Generator(seed: seedA, factor: 16807)
        var generatorB = Generator(seed: seedB, factor: 48271)

        var count = 0
        for _ in 0 ..< 5_000_000 {
            let a = generatorA.nextValue { $0.isMultiple(of: 4) }
            let b = generatorB.nextValue { $0.isMultiple(of: 8) }

            if Judge.accepts(a, b) {
                count += 1
            }
        }

        return count
    }

    private func parseSeeds(from input: Input) -> (Int, Int) {
        let seeds = input.lines.map { $0.integers.first! }
        return (seeds[0], seeds[1])
    }
}

private enum Judge {
    private static let mask = 0b1111111111111111

    static func accepts(_ a: Int, _ b: Int) -> Bool {
        (a & mask) == (b & mask)
    }
}

private struct Generator {
    let factor: Int
    private var returned: Int

    init(seed: Int, factor: Int) {
        returned = seed
        self.factor = factor
    }

    mutating func nextValue(where predicate: (Int) -> Bool = { _ in true }) -> Int {
        repeat {
            returned = (returned * factor) % 2_147_483_647
        } while !predicate(returned)
        return returned
    }
}
