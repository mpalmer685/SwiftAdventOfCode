import AOCKit

struct SprawlingWarehouse: Puzzle {
    static let day = 11

    func part1(input: Input) async throws -> Int {
        let instructions = parseInstructions(from: input)
        return Program(instructions: instructions).execute(startingAccumulator: 2026)
    }

    func part2(input: Input) async throws -> Int {
        let instructions = parseInstructions(from: input)
        return Program(instructions: instructions).countInputs(returning: 2026)
    }

    private func parseInstructions(from input: Input) -> [Instruction] {
        let condition = Parse {
            " if acc "
            CharacterSet(charactersIn: "<>")
            " "
            Int.parser()
        }.map { comparison, value in
            comparison == "<"
                ? Instruction.Condition.lessThan(value)
                : Instruction.Condition.greaterThan(value)
        }
        let add = Parse {
            "acc + "
            Int.parser()
        }.map { Instruction.Operation.add($0) }
        let subtract = Parse(input: Substring.self) {
            Int.parser()
            " - acc"
        }.map { Instruction.Operation.subtractFrom($0) }

        let linePattern = Parse {
            "acc = "
            OneOf {
                add
                subtract
            }
            Optionally {
                condition
            }
        }.map { Instruction(operation: $0, condition: $1) }

        let inputPattern = Many { linePattern } separator: { "\n" }

        guard let instructions = try? inputPattern.parse(input.raw) else {
            fatalError("Failed to parse input")
        }

        return instructions
    }
}

private struct Program {
    let instructions: [Instruction]

    func execute(startingAccumulator: Int) -> Int {
        instructions.reduce(startingAccumulator) { acc, instruction in
            instruction.execute(using: acc)
        }
    }

    func countInputs(returning output: Int) -> Int {
        instructions
            .reversed()
            .reduce([output ... output]) { output, instruction in
                output
                    .flatMap { instruction.inverse(from: $0) }
                    .merged()
            }
            .sum(of: \.count)
    }
}

private struct Instruction {
    let operation: Operation
    let condition: Condition?

    func execute(using acc: Int) -> Int {
        if let condition, !condition.satisfies(acc) {
            return acc
        }

        return operation.apply(to: acc)
    }

    func inverse(from output: ClosedRange<Int>) -> [ClosedRange<Int>] {
        if let condition {
            let unchanged = output.trimmed { !condition.satisfies($0) }
            let changed = operation.inverse(from: output).trimmed { condition.satisfies($0) }
            return Array([unchanged, changed].compacted())
        }

        return [operation.inverse(from: output)]
    }

    enum Operation {
        case add(Int)
        case subtractFrom(Int)

        func apply(to value: Int) -> Int {
            switch self {
                case let .add(other): value + other
                case let .subtractFrom(other): other - value
            }
        }

        func inverse(from output: ClosedRange<Int>) -> ClosedRange<Int> {
            switch self {
                case let .add(value):
                    (output.lowerBound - value) ... (output.upperBound - value)
                case let .subtractFrom(value):
                    (value - output.upperBound) ... (value - output.lowerBound)
            }
        }
    }

    enum Condition {
        case lessThan(Int)
        case greaterThan(Int)

        func satisfies(_ value: Int) -> Bool {
            switch self {
                case let .lessThan(target): value < target
                case let .greaterThan(target): value > target
            }
        }
    }
}

private extension ClosedRange where Bound: Strideable, Bound.Stride: SignedInteger {
    func trimmed(where predicate: (Bound) throws -> Bool) rethrows -> ClosedRange<Bound>? {
        let first = try predicate(lowerBound)
        let last = try predicate(upperBound)

        switch (first, last) {
            case (true, true): return self
            case (false, false): return nil
            default: break
        }

        // Invariant: predicate(low) == first, predicate(high) != first.
        var low = lowerBound
        var high = upperBound
        while low.distance(to: high) > 1 {
            let mid = low.advanced(by: low.distance(to: high) / 2)
            if try predicate(mid) == first {
                low = mid
            } else {
                high = mid
            }
        }

        // lo and hi are now adjacent, straddling the boundary.
        return first ? lowerBound ... low : high ... upperBound
    }

    func merged(with other: ClosedRange) -> Self? {
        guard overlaps(other) || upperBound.advanced(by: 1) == other.lowerBound else {
            return nil
        }
        return Swift.min(lowerBound, other.lowerBound) ... Swift.max(upperBound, other.upperBound)
    }
}

private extension [ClosedRange<Int>] {
    func merged() -> Self {
        sorted(using: \.lowerBound)
            .reduce(into: []) { result, range in
                if let last = result.last, let merged = last.merged(with: range) {
                    result[result.count - 1] = merged
                } else {
                    result.append(range)
                }
            }
    }
}

extension SprawlingWarehouse: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.example).expects(part1: 3545, part2: 40),
        ]
    }
}
