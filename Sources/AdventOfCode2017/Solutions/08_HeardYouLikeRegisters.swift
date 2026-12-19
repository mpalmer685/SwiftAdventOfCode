import AOCKit

struct HeardYouLikeRegisters: Puzzle {
    static let day = 8

    func part1(input: Input) async throws -> Int {
        var program = try parseProgram(from: input)
        program.execute()
        return program.maxValue
    }

    func part2(input: Input) async throws -> Int {
        var program = try parseProgram(from: input)
        var maxSeen = 0
        program.execute { registers in
            let cycleMax = registers.max(of: \.value) ?? 0
            maxSeen = max(maxSeen, cycleMax)
        }

        return maxSeen
    }

    private func parseProgram(from input: Input) throws -> Program {
        let conditionPattern = Parse {
            " if "
            CharacterSet.lowercaseLetters.map(String.init)
            " "
            OneOf {
                "==".map { Instruction.Condition.equal }
                "!=".map { Instruction.Condition.notEqual }
                "<=".map { Instruction.Condition.lessThanOrEqual }
                ">=".map { Instruction.Condition.greaterThanOrEqual }
                "<".map { Instruction.Condition.lessThan }
                ">".map { Instruction.Condition.greaterThan }
            }
            " "
            Int.parser()
        }.map { register, buildCondition, value in
            buildCondition(register, value)
        }

        let modificationPattern = Parse {
            OneOf {
                "inc".map { Instruction.Modification.increment }
                "dec".map { Instruction.Modification.decrement }
            }
            " "
            Int.parser()
        }.map { buildModification, value in buildModification(value) }

        let linePattern = Parse(Instruction.init(register:modification:condition:)) {
            CharacterSet.lowercaseLetters.map(String.init)
            " "
            modificationPattern
            conditionPattern
        }

        let instructions = try input.parseLines(using: linePattern)

        return Program(instructions)
    }
}

private struct Program {
    private let instructions: [Instruction]

    private var registers: [String: Int]

    init(_ instructions: [Instruction]) {
        self.instructions = instructions
        registers = [:]
    }

    var maxValue: Int {
        registers.max(of: \.value) ?? 0
    }

    mutating func execute(_ onCycle: (([String: Int]) -> Void) = { _ in }) {
        for instruction in instructions where instruction.condition.isSatisfied(by: registers) {
            instruction.execute(on: &registers)
            onCycle(registers)
        }
    }
}

private struct Instruction {
    let register: String
    let modification: Modification
    let condition: Condition

    func execute(on registers: inout [String: Int]) {
        let startingValue = registers[register, default: 0]
        let nextValue = switch modification {
            case let .increment(value): startingValue + value
            case let .decrement(value): startingValue - value
        }
        registers[register] = nextValue
    }

    enum Modification {
        case increment(Int)
        case decrement(Int)
    }

    enum Condition {
        case equal(String, Int)
        case notEqual(String, Int)
        case lessThan(String, Int)
        case lessThanOrEqual(String, Int)
        case greaterThan(String, Int)
        case greaterThanOrEqual(String, Int)

        func isSatisfied(by registers: [String: Int]) -> Bool {
            switch self {
                case let .equal(register, value):
                    registers[register, default: 0] == value
                case let .notEqual(register, value):
                    registers[register, default: 0] != value
                case let .lessThan(register, value):
                    registers[register, default: 0] < value
                case let .lessThanOrEqual(register, value):
                    registers[register, default: 0] <= value
                case let .greaterThan(register, value):
                    registers[register, default: 0] > value
                case let .greaterThanOrEqual(register, value):
                    registers[register, default: 0] >= value
            }
        }
    }
}

extension HeardYouLikeRegisters: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.example).expects(part1: 1, part2: 10),
        ]
    }
}
