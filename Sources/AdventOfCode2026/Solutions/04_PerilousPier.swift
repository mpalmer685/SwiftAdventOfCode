import AOCKit

struct PerilousPier: Puzzle {
    static let day = 4

    func part1(input: Input) async throws -> Int {
        let lines = input.lines.characters
        return lines.sum { minimumInstructionCount(for: $0) }
    }

    func part2(input: Input) async throws -> Int {
        let barcode = input.lines.characters.flattened
        return shortestRepeatingPatternLength(in: barcode)
    }

    private func minimumInstructionCount(for barcode: [Character]) -> Int {
        if isTrivial(barcode) {
            return 1
        }

        return shortestRepeatingPatternLength(in: barcode)
    }

    private func isTrivial(_ barcode: [Character]) -> Bool {
        isTrivial(Set(barcode))
    }

    private func isTrivial(_ characters: Set<Character>) -> Bool {
        characters.count == 1
            || (characters.count == 2 && characters.contains("?"))
    }

    private func shortestRepeatingPatternLength(in barcode: [Character]) -> Int {
        let length = barcode.count
        search: for patternLength in 2 ... length {
            for start in 0 ..< patternLength {
                var characters = Set<Character>()
                for index in stride(from: start, to: length, by: patternLength) {
                    characters.insert(barcode[index])
                    if !isTrivial(characters) {
                        continue search
                    }
                }
            }
            return patternLength
            // let repeats = barcode.chunks(ofCount: patternLength).map(Array.init)
            // let slices = (0 ..< patternLength).map { index in
            //     repeats.map { index < $0.count ? $0[index] : nil }.compactMap(\.self)
            // }
            // if slices.allSatisfy(isTrivial) {
            //     return patternLength
            // }
        }
        return barcode.count
    }
}

extension PerilousPier: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("??????")).expects(part1: 1),
            .given(.raw("???b??")).expects(part1: 1),
            .given(.raw("?r?????")).expects(part1: 1),
            .given(.raw("??bb????")).expects(part1: 1),
            .given(.raw("rgbrgbrgbr")).expects(part1: 3),
            .given(.raw("?rv")).expects(part1: 2),

            .given(.example(1)).expects(part1: 16),
            .given(.example(2)).expects(part2: 16),
        ]
    }
}
