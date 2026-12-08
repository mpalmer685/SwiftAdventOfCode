import AOCKit

struct LavaFlows: Puzzle {
    static let day = 7

    func part1(input: Input) async throws -> String {
        let instructions = parseInstructions(from: input)
        guard let shovelInstruction = instructions["SHOVEL"] else {
            fatalError("No instruction for shovel")
        }
        let shovelLocation = resolveLocation(from: shovelInstruction, using: instructions)
        return "\(shovelLocation.x),\(shovelLocation.y)"
    }

    func part2(input: Input) async throws -> String {
        let instructions = parseInstructions(from: input)
        guard let xInstruction = instructions["X"] else {
            fatalError("No instruction for X")
        }
        let xLocation = resolveLocation(from: xInstruction, using: instructions)
        return "\(xLocation.x),\(xLocation.y)"
    }

    private func resolveLocation(
        from instruction: Instruction,
        using instructions: [String: Instruction],
    ) -> Point2D {
        switch instruction {
            case let .absolute(location):
                return location
            case let .relative(id, offset):
                guard let other = instructions[id]
                else { fatalError("Can't find relative instruction for \(id)") }
                let otherLocation = resolveLocation(from: other, using: instructions)
                return otherLocation + offset
            case let .between(first, second):
                guard let firstInstruction = instructions[first],
                      let secondInstruction = instructions[second]
                else {
                    fatalError("Couldn't find a between instruction")
                }
                let firstLocation = resolveLocation(from: firstInstruction, using: instructions)
                let secondLocation = resolveLocation(from: secondInstruction, using: instructions)
                return firstLocation + (secondLocation - firstLocation) / 2
        }
    }

    private func parseInstructions(from input: Input) -> [String: Instruction] {
        let absolutePattern = Parse {
            CharacterSet.uppercaseLetters
            " is at "
            Int.parser()
            ","
            Int.parser()
        }.map { id, x, y in (String(id), Instruction.absolute(Point2D(x, y))) }
        let relativePattern = Parse {
            CharacterSet.uppercaseLetters
            " is "
            Int.parser()
            ","
            Int.parser()
            " from "
            CharacterSet.uppercaseLetters
        }.map { id, dx, dy, otherId in (
            String(id),
            Instruction.relative(String(otherId), Vector2D(dx, dy)),
        ) }
        let betweenPattern = Parse {
            CharacterSet.uppercaseLetters
            " is between "
            CharacterSet.uppercaseLetters
            " and "
            CharacterSet.uppercaseLetters
        }
        .map { id, first, second in
            (String(id), Instruction.between(String(first), String(second)))
        }
        let linePattern = OneOf {
            absolutePattern
            relativePattern
            betweenPattern
        }
        let inputPattern = Many { linePattern } separator: { "\n" }

        guard let keysAndValues = try? inputPattern.parse(input.raw) else {
            fatalError("Failed to parse input")
        }

        return .init(keysAndValues) { current, _ in current }
    }
}

private enum Instruction {
    case absolute(Point2D)
    case relative(String, Vector2D)
    case between(String, String)
}

extension LavaFlows: TestablePuzzle {
    var testCases: [TestCase<String, String>] {
        [
            .given(.example).expects(part1: "10185,13797"),
        ]
    }
}

/*

 A = (1,1)
 B = (5,5)

 A-B = (-4,-4)
 (A-B)/2 = (-2,-2)
 A-(A-B)/2 = (1,1)-(-2,-2) = (3,3)
 B+(A-B)/2 = (5,5)+(-2,-2) = (3,3)

 B-A = (4,4)
 (B-A)/2 = (2,2)
 B-(B-A)/2 = (5,5)-(2,2) = (3,3)
 A+(B-A)/2 = (1,1)+(2,2) = (3,3)

 */
