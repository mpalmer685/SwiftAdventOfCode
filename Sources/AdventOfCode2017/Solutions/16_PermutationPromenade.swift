import AOCKit

struct PermutationPromenade: Puzzle {
    static let day = 16

    func part1(input: Input) async throws -> String {
        try DanceLine(moves: parseMoves(from: input)).orderAfterCycle()
    }

    func part2(input: Input) async throws -> String {
        try DanceLine(moves: parseMoves(from: input)).orderAfter(cycles: 1_000_000_000)
    }

    private func parseMoves(from input: Input) throws -> [DanceMove] {
        try input.parse(using: Many {
            OneOf {
                Parse {
                    "s"
                    Int.parser()
                }.map(DanceMove.spin)
                Parse {
                    "x"
                    Int.parser()
                    "/"
                    Int.parser()
                }.map(DanceMove.exchange)
                Parse {
                    "p"
                    CharacterSet.lowercaseLetters.map(String.init)
                    "/"
                    CharacterSet.lowercaseLetters.map(String.init)
                }.map { DanceMove.partner($0.0.first!, $0.1.first!) }
            }
        } separator: {
            ","
        } terminator: {
            End()
        })
    }
}

private extension Character {
    init(alphabeticIndex: Int) {
        guard let scalar = UnicodeScalar(alphabeticIndex + 97) else {
            fatalError("Invalid index: \(alphabeticIndex)")
        }
        self.init(scalar)
    }
}

private struct DanceLine {
    private static let start = (0 ... 15).map { Character(alphabeticIndex: $0) }

    private let moves: [DanceMove]

    init(moves: [DanceMove]) {
        self.moves = moves
    }

    func orderAfterCycle() -> String {
        nextArrangement(from: Self.start).map(String.init).joined()
    }

    func orderAfter(cycles: Int) -> String {
        var line = Self.start
        var positions: [[Character]] = []

        repeat {
            positions.append(line)
            line = nextArrangement(from: line)
        } while line != Self.start

        let order = positions[cycles % positions.count]
        return order.map(String.init).joined()
    }

    private func nextArrangement(from line: [Character]) -> [Character] {
        var line = line
        for move in moves {
            line.apply(move: move)
        }
        return line
    }
}

private extension [Character] {
    mutating func apply(move: DanceMove) {
        switch move {
            case let .spin(fromEnd):
                rotate(toStartAt: count - fromEnd)
            case let .exchange(a, b):
                swapAt(a, b)
            case let .partner(a, b):
                guard let aIndex = firstIndex(of: a),
                      let bIndex = firstIndex(of: b)
                else {
                    fatalError()
                }
                swapAt(aIndex, bIndex)
        }
    }

    func applying(move: DanceMove) -> Self {
        var copy = self
        copy.apply(move: move)
        return copy
    }
}

private enum DanceMove {
    case spin(Int)
    case exchange(Int, Int)
    case partner(Character, Character)
}
