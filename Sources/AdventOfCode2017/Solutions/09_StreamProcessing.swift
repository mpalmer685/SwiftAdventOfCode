import AOCKit

struct StreamProcessing: Puzzle {
    static let day = 9

    func part1(input: Input) async throws -> Int {
        Processor(stream: input.raw).process().groups.sum
    }

    func part2(input: Input) async throws -> Int {
        Processor(stream: input.raw).process().garbage.sum(of: \.count)
    }
}

private struct Processor {
    let stream: String

    func process() -> (groups: [Int], garbage: [String]) {
        var groups: [Int] = []
        var garbage: [String] = []
        var scanner = Scanner(stream)

        while scanner.hasMore {
            scanner.skipTo(anyCharacterIn: "<{!")
            switch scanner.next() {
                case "!": scanner.skip(count: 1)
                case "<": garbage.append(scanner.scanGarbage())
                case "{":
                    let scanned = scanner.scanGroups()
                    groups += scanned.groups
                    garbage += scanned.garbage
                default: fatalError()
            }
        }

        return (groups, garbage)
    }
}

private extension Scanner where C == String {
    @discardableResult
    mutating func skipTo(anyCharacterIn string: String) -> Bool {
        let characterSet = CharacterSet(charactersIn: string)
        return skip(while: { !characterSet.contains($0) })
    }

    mutating func scanTo(anyCharacterIn string: String) -> Substring {
        let characterSet = CharacterSet(charactersIn: string)
        return scan(while: { !characterSet.contains($0) })
    }

    mutating func scanGroups() -> (groups: [Int], garbage: [String]) {
        var groups = [1]
        var garbage: [String] = []

        while hasMore {
            skipTo(anyCharacterIn: "<{}!")
            switch next() {
                case "!": skip(count: 1)
                case "<": garbage.append(scanGarbage())
                case "{":
                    let scanned = scanGroups()
                    groups += scanned.groups.map { $0 + 1 }
                    garbage += scanned.garbage
                case "}":
                    return (groups, garbage)
                default: fatalError()
            }
        }

        return (groups, garbage)
    }

    mutating func scanGarbage() -> String {
        var garbage = ""

        while hasMore {
            garbage += scanTo(anyCharacterIn: "!>")
            switch next() {
                case "!":
                    skip(count: 1)
                case ">":
                    return garbage
                default:
                    fatalError()
            }
        }

        return garbage
    }
}

private extension CharacterSet {
    func contains(_ c: Character) -> Bool {
        contains(c.unicodeScalars.first!)
    }
}

extension StreamProcessing: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("{}")).expects(part1: 1),
            .given(.raw("{{{}}}")).expects(part1: 6),
            .given(.raw("{{},{}}")).expects(part1: 5),
            .given(.raw("{{{},{},{{}}}}")).expects(part1: 16),
            .given(.raw("{<a>,<a>,<a>,<a>}")).expects(part1: 1),
            .given(.raw("{{<ab>},{<ab>},{<ab>},{<ab>}}")).expects(part1: 9),
            .given(.raw("{{<!!>},{<!!>},{<!!>},{<!!>}}")).expects(part1: 9),
            .given(.raw("{{<a!>},{<a!>},{<a!>},{<ab>}}")).expects(part1: 3),
        ]
    }
}
