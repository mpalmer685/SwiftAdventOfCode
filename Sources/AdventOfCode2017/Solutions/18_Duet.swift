import AOCKit

@TestCase(.example, part1: 4)
struct Duet: Puzzle {
    static let day = 18

    func part1(input: Input) async throws -> Int {
        let instructions = try parseInstructions(from: input)
        var program = SoloModeProgram(instructions: instructions)
        return program.run()
    }

    func part2(input: Input) async throws -> Int {
        let instructions = try parseInstructions(from: input)
        var program = DuetModeProgram(instructions: instructions)
        return program.run()
    }

    private func parseInstructions(from input: Input) throws -> [Instruction] {
        try input.parseLines {
            Instruction.parser()
        }
    }
}

private struct SoloModeProgram {
    private var interpreter: Interpreter

    init(instructions: [Instruction]) {
        interpreter = Interpreter(instructions: instructions)
    }

    mutating func run() -> Int {
        var lastSent = 0

        while !interpreter.isIdle {
            let result = interpreter.step()
            switch result {
                case let .snd(value):
                    lastSent = value
                case let .rcv(value, _):
                    if value != 0 {
                        return lastSent
                    }
                    interpreter.receive(.advance)
                default:
                    break
            }
        }

        return lastSent
    }
}

private struct DuetModeProgram {
    private var interpreter0: Interpreter
    private var interpreter1: Interpreter

    private var queue0 = MessageQueue()
    private var queue1 = MessageQueue()

    init(instructions: [Instruction]) {
        interpreter0 = Interpreter(instructions: instructions, registers: ["p": 0])
        interpreter1 = Interpreter(instructions: instructions, registers: ["p": 1])
    }

    mutating func run() -> Int {
        while !(interpreter0.isIdle && interpreter1.isIdle) {
            step(&interpreter0, inputQueue: queue0, outputQueue: queue1)
            step(&interpreter1, inputQueue: queue1, outputQueue: queue0)
        }

        return queue0.sendCount
    }

    private func step(
        _ interpreter: inout Interpreter,
        inputQueue: MessageQueue,
        outputQueue: MessageQueue,
    ) {
        let result = interpreter.step()
        switch result {
            case let .snd(value):
                outputQueue.send(value)
            case let .rcv(_, register):
                interpreter.receive(.receive(inputQueue.receive(), register))
            default:
                break
        }
    }
}

private class MessageQueue {
    var queue: [Int] = []
    var sendCount = 0

    func send(_ item: Int) {
        queue.append(item)
        sendCount += 1
    }

    func receive() -> Int? {
        queue.isEmpty ? nil : queue.removeFirst()
    }
}

private struct Interpreter {
    private let instructions: [Instruction]
    private var registers: [Character: Int]
    private var position = 0

    private(set) var isIdle = false

    init(instructions: [Instruction], registers: [Character: Int] = [:]) {
        self.instructions = instructions
        self.registers = registers
    }

    mutating func step() -> StepResult? {
        guard instructions.indices.contains(position) else {
            isIdle = true
            return nil
        }

        let instruction = instructions[position]
        switch instruction {
            case let .snd(v):
                let value = value(of: v)
                position += 1
                return .snd(value)
            case let .set(c, v):
                registers[c, default: 0] = value(of: v)
                position += 1
            case let .add(c, v):
                registers[c, default: 0] += value(of: v)
                position += 1
            case let .mul(c, v):
                registers[c, default: 0] *= value(of: v)
                position += 1
            case let .mod(c, v):
                let register = registers[c, default: 0]
                registers[c] = register.modulo(value(of: v))
                position += 1
            case let .rcv(register):
                let value = value(of: register)
                return .rcv(value, register)
            case let .jgz(x, y):
                if value(of: x) > 0 {
                    position += value(of: y)
                } else {
                    position += 1
                }
        }

        return nil
    }

    private func value(of v: InstructionValue) -> Int {
        switch v {
            case let .integer(i): i
            case let .register(c): registers[c, default: 0]
        }
    }

    private func value(of register: Character) -> Int {
        registers[register, default: 0]
    }

    mutating func receive(_ message: Message) {
        switch message {
            case .advance:
                position += 1
            case let .receive(value, register):
                if let value {
                    isIdle = false
                    registers[register] = value
                    position += 1
                } else {
                    isIdle = true
                }
        }
    }

    enum StepResult {
        case snd(Int)
        case rcv(Int, Character)
    }

    enum Message {
        case advance
        case receive(Int?, Character)
    }
}

private enum Instruction {
    case snd(InstructionValue)
    case set(Character, InstructionValue)
    case add(Character, InstructionValue)
    case mul(Character, InstructionValue)
    case mod(Character, InstructionValue)
    case rcv(Character)
    case jgz(InstructionValue, InstructionValue)

    static func parser() -> some Parser<Substring, Self> {
        OneOf {
            Parse {
                "snd "
                InstructionValue.parser()
            }.map(snd)
            Parse {
                "set "
                First()
                " "
                InstructionValue.parser()
            }.map(set)
            Parse {
                "add "
                First()
                " "
                InstructionValue.parser()
            }.map(add)
            Parse {
                "mul "
                First()
                " "
                InstructionValue.parser()
            }.map(mul)
            Parse {
                "mod "
                First()
                " "
                InstructionValue.parser()
            }.map(mod)
            Parse {
                "rcv "
                First()
            }.map(rcv)
            Parse {
                "jgz "
                InstructionValue.parser()
                " "
                InstructionValue.parser()
            }.map(jgz)
        }
    }
}

private enum InstructionValue {
    case register(Character)
    case integer(Int)

    static func parser() -> some Parser<Substring, Self> {
        OneOf {
            Int.parser().map { .integer($0) }
            First().filter(\.isLetter).map { .register($0) }
        }
    }
}
