import AOCKit

struct RhythmicFactory: Puzzle {
    static let day = 5

    func part1(input: Input) async throws -> Int {
        let buttons = input.words.raw.map(Button.from)
        return buttons
            .flatMap { Array(repeating: $0, count: 3) }
            .permutations(ofCount: 0 ... 3)
            .reduce(into: Set<Int>()) { results, sequence in
                let result = sequence.reduce(0) { $0.afterPressing($1) }
                results.insert(result)
            }
            .sum
    }

    func part2(input: Input) async throws -> Int {
        let buttons = input.words.raw.map(Button.from)

        struct Pathfinder: Graph {
            let buttons: [Button]

            func neighbors(of node: Int) -> [Int] {
                buttons
                    .map { node.afterPressing($0) }
                    .filter { $0.digits.count <= 4 }
            }
        }

        return Pathfinder(buttons: buttons).nodesAccessible(from: 0).keys.sum
    }
}

private enum Button {
    case append(Int)
    case multiply(Int)
    case divide(Int)
    case replace(Int, Int)
    case octal
    case backspace

    static func from(_ string: String) -> Self {
        if let m = string.firstMatch(of: /\[(\d)]/), let n = Int(m.1) {
            .append(n)
        } else if let m = string.firstMatch(of: /\[\*(\d)]/), let n = Int(m.1) {
            .multiply(n)
        } else if let m = string.firstMatch(of: /\[\/(\d)]/), let n = Int(m.1) {
            .divide(n)
        } else if let m = string.firstMatch(of: /\[(\d)->(\d)]/), let a = Int(m.1),
                  let b = Int(m.2)
        {
            .replace(a, b)
        } else if string == "[oct]" {
            .octal
        } else if string == "[bksp]" {
            .backspace
        } else {
            fatalError("Unknown button: \(string)")
        }
    }
}

private extension Int {
    func afterPressing(_ button: Button) -> Self {
        switch button {
            case let .append(n):
                return self * 10 + n
            case let .multiply(n):
                return self * n
            case let .divide(n):
                return self / n
            case let .replace(a, b):
                let str = String(self)
                let replaced = str.replacingOccurrences(of: String(a), with: String(b))
                return Int(replaced) ?? 0
            case .octal:
                return Int(String(self, radix: 8)) ?? 0
            case .backspace:
                let str = String(self)
                let truncated = String(str.dropLast())
                return Int(truncated) ?? 0
        }
    }
}
