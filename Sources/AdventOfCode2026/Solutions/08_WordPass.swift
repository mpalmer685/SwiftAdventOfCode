import AOCKit

struct WordPass: Puzzle {
    static let day = 8

    func part1(input: Input) async throws -> String {
        let (seed, startIndex, length) = parse(input)
        let goalLength = startIndex + length

        var s = seed, n = 1
        while s.count < goalLength {
            let substring = s.dropFirst(n - 1).prefix(n).reversed()
            s += substring
            n += 1
        }

        return String(s.dropFirst(startIndex - 1).prefix(length))
    }

    func part2(input: Input) async throws -> String {
        let (seed, startIndex, length) = parse(input)
        let startIndexOffset = 100_000_000_000_000

        let characters = (0 ..< length).map { offset in
            let index = startIndexOffset + startIndex - 1 + offset
            return determineCharacter(at: index, from: seed)
        }

        return String(characters)
    }

    private func parse(_ input: Input) -> (seed: String, startIndex: Int, length: Int) {
        let parser = Parse {
            "Seed: "
            CharacterSet.lowercaseLetters
            "\nPassword start: "
            Int.parser()
            "\nPassword length: "
            Int.parser()
        }

        guard let (seed, start, length) = try? parser.parse(input.raw) else {
            fatalError("Failed to parse input")
        }

        return (String(seed), start, length)
    }

    private func determineCharacter(at index: Int, from seed: String) -> Character {
        if index < seed.count {
            return seed[index]
        }

        // the step that added the character at the index we're looking for
        let step = Int(ceil(-0.5 + sqrt(1 - 8 * Double(seed.count - index - 1)) / 2))
        // the index in the string the character was copied from in the step determined above
        let copiedFrom = (step - 1) + (seed.count + step.triangle - 1 - index)
        // find the character at that "source" index
        return determineCharacter(at: copiedFrom, from: seed)
    }
}

extension WordPass: TestablePuzzle {
    var testCases: [TestCase<String, String>] {
        [
            .given(.example).expects(part1: "dceacbed", part2: "edebcaac"),
        ]
    }
}
