import AOCKit

struct HighEntropyPassphrases: Puzzle {
    static let day = 4

    func part1(input: Input) async throws -> Int {
        let passphrases = input.lines.words.raw
        return passphrases.count { words in
            Set(words).count == words.count
        }
    }

    func part2(input: Input) async throws -> Int {
        let passphrases = input.lines.words.raw
        return passphrases.count { words in
            Set(words.map { Array($0).sorted() }).count == words.count
        }
    }
}
