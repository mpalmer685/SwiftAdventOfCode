import AOCKit

struct LavaFlows: Puzzle {
    static let day = 7

    func part1(input: Input) async throws -> String {
        let instructions = parseInstructions(from: input)
        let instructionById = Dictionary(instructions) { current, _ in current }
        guard let shovelInstruction = instructionById["SHOVEL"] else {
            fatalError("No instruction for shovel")
        }
        let shovelLocation = resolveLocation(from: shovelInstruction, using: instructionById)
        return "\(shovelLocation.x),\(shovelLocation.y)"
    }

    func part2(input: Input) async throws -> String {
        let instructions = parseInstructions(from: input)
        let columns = matrixColumnIndices(for: instructions)
        guard let xColumn = columns["X"] else { fatalError("No column for X") }

        let xRows = buildRows(
            from: instructions,
            using: columns,
            positionComponent: \.x,
            vectorComponent: \.dx,
        )
        let yRows = buildRows(
            from: instructions,
            using: columns,
            positionComponent: \.y,
            vectorComponent: \.dy,
        )

        let x = coordinateOfColumn(at: xColumn, from: xRows)
        let y = coordinateOfColumn(at: xColumn, from: yRows)

        return "\(x),\(y)"
    }

    private func matrixColumnIndices(for instructions: [(String, Instruction)]) -> [String: Int] {
        var columns = instructions.reduce(into: [String: Int]()) { columns, line in
            let (baseId, instruction) = line
            var ids = [baseId]
            switch instruction {
                case let .between(first, second):
                    ids += [first, second]
                case let .relative(other, _):
                    ids.append(other)
                default:
                    break
            }
            for id in ids where columns[id] == nil {
                columns[id] = columns.count
            }
        }
        columns["constant"] = columns.count
        return columns
    }

    private func buildRows(
        from instructions: [(String, Instruction)],
        using columns: [String: Int],
        positionComponent: (Point2D) -> Int,
        vectorComponent: (Vector2D) -> Int,
    ) -> [[Int]] {
        instructions.map { baseId, instruction in
            let coefficients = switch instruction {
                case let .absolute(position):
                    [(baseId, 1), ("constant", positionComponent(position))]
                case let .relative(other, offset):
                    [(baseId, 1), (other, -1), ("constant", vectorComponent(offset))]
                case let .between(first, second):
                    [(baseId, 2), (first, -1), (second, -1), ("constant", 0)]
            }

            var row = Array(repeating: 0, count: columns.count)
            for (id, coefficient) in coefficients {
                guard let index = columns[id] else { fatalError() }
                row[index] = coefficient
            }

            return row
        }
    }

    private func coordinateOfColumn(at index: Int, from rows: [[Int]]) -> Int {
        let matrix = Matrix<Rational>(integers: rows)
        let columnValue = matrix.solveAugmented().value(ofVariable: index)
        guard case let .determined(value) = columnValue, let integer = value.integerValue else {
            fatalError("solution not found")
        }
        return integer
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

    private func parseInstructions(from input: Input) -> [(String, Instruction)] {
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

        guard let instructions = try? inputPattern.parse(input.raw) else {
            fatalError("Failed to parse input")
        }

        return instructions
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
