import AOCKit

struct RecursiveCircus: Puzzle {
    static let day = 7

    func part1(input: Input) async throws -> String {
        let tower = parseTower(from: input)
        return tower.root.name
    }

    func part2(input: Input) async throws -> Int {
        let tower = parseTower(from: input)
        return tower.weightNeededToBalance()
    }

    private func parseTower(from input: Input) -> Tower {
        let program = Parse {
            CharacterSet.lowercaseLetters
            " ("
            Int.parser()
            ")"
            Optionally {
                " -> "
                Many { CharacterSet.lowercaseLetters } separator: { ", " }
            }
        }.map { id, weight, childIds in
            let name = String(id)
            let children = if let childIds {
                childIds.map(String.init)
            } else {
                [String]()
            }

            return Program(name: name, weight: weight, children: children)
        }

        let inputPattern = Many { program } separator: { "\n" }

        guard let programs = try? inputPattern.parse(input.raw) else {
            fatalError("Failed to parse input")
        }

        return Tower(programs)
    }
}

private struct Tower {
    let programs: [String: Program]

    init(_ programs: [Program]) {
        self.programs = .init(uniqueKeysWithValues: programs.map { ($0.name, $0) })
    }

    private func program(named name: String) -> Program {
        guard let program = programs[name] else { fatalError() }
        return program
    }

    var root: Program {
        let programsWithChildren = programs.values.filter(\.children.isNotEmpty)
        let root = programsWithChildren.first { program in
            !programsWithChildren.contains { $0 != program && $0.children.contains(program.name) }
        }
        guard let root else {
            fatalError("No root found")
        }
        return root
    }

    func weightNeededToBalance() -> Int {
        let totalWeights = totalWeights()
        guard let weight = weightNeeded(toBalance: root.name, given: totalWeights) else {
            fatalError()
        }
        return weight
    }

    private func weightNeeded(toBalance nodeId: String, given totalWeights: [String: Int]) -> Int? {
        let base = program(named: nodeId)
        let weightCounts: [Int: Int] = base.children
            .reduce(into: [:]) { counts, programName in
                guard let totalWeight = totalWeights[programName] else { fatalError() }
                counts[totalWeight, default: 0] += 1
            }
        let isUnbalanced = weightCounts.contains { $0.value == 1 } &&
            weightCounts.contains { $0.value > 1 }

        guard isUnbalanced else { return nil }

        let unbalancedNodeName = base.children.first { programName in
            guard let totalWeight = totalWeights[programName] else { fatalError() }
            return weightCounts[totalWeight] == 1
        }
        guard let unbalancedNodeName else { fatalError() }

        if let weightNeeded = weightNeeded(toBalance: unbalancedNodeName, given: totalWeights) {
            return weightNeeded
        }

        // all children of this node are balanced, so it's this node we need to adjust
        guard let targetWeight = weightCounts.first(where: { $0.value > 1 })?.key,
              let unbalancedWeight = totalWeights[unbalancedNodeName]
        else {
            fatalError()
        }

        return program(named: unbalancedNodeName).weight + targetWeight - unbalancedWeight
    }

    private func totalWeights() -> [String: Int] {
        @discardableResult
        func totalWeightForChildren(of nodeId: String, weights: inout [String: Int]) -> Int {
            let program = program(named: nodeId)
            var totalWeight = program.weight
            for child in program.children {
                totalWeight += totalWeightForChildren(of: child, weights: &weights)
            }
            weights[program.name] = totalWeight
            return totalWeight
        }

        var weights: [String: Int] = [:]
        totalWeightForChildren(of: root.name, weights: &weights)

        return weights
    }
}

private struct Program: Equatable {
    let name: String
    let weight: Int
    let children: [String]
}

extension RecursiveCircus: TestablePuzzle {
    var testCases: [TestCase<String, Int>] {
        [
            .given(.example).expects(part1: "tknk", part2: 60),
        ]
    }
}
