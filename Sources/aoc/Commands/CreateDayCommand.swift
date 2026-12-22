import ArgumentParser
import CLISpinner
import Files
import Foundation
import Rainbow

struct CreateDayCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "day",
        abstract: "Create a new Advent of Code solution",
    )

    @Option(name: .long)
    var year: Int

    @Option(name: .shortAndLong)
    var day: Int

    @Argument var puzzleTitle: [String]

    @Flag(name: .long)
    var dryRun = false

    private var moduleName: String { "AdventOfCode\(year)" }
    private var solutionsPath: String { "Sources/\(moduleName)/Solutions" }
    private var dayPrefix: String { String(format: "%02d_", day) }

    func validate() throws {
        let typeName = typeNameFromPuzzleTitle()
        guard typeName.wholeMatch(of: /^[A-Z][A-Za-z0-9]*$/) != nil else {
            throw ValidationError("Invalid type name: \(typeName)")
        }
        guard AOCCommand.events.contains(where: { $0.year == year }) else {
            let createEventCommand = "aoc create event --year \(year)".bold.cyan
            throw ValidationError(
                "No event for \(String(year).bold); run \(createEventCommand) first.",
            )
        }
        guard (1 ... 25).contains(day) else {
            throw ValidationError("Day should be between 1 and 25")
        }
    }

    func run() throws {
        for step in try steps(typeName: typeName()) {
            let outcome = try step.perform(in: .current, dryRun: dryRun)
            print("\(outcome.label(dryRun: dryRun)) \(step.summary)")
        }
    }

    private func steps(typeName: String) -> [any CreateStep] {
        [
            CreateSolutionFile(containingFolder: solutionsPath, day: day, typeName: typeName),
            RegisterPuzzle(
                pathFromRoot: "Sources/\(moduleName)/aoc\(year).swift",
                typeName: typeName,
            ),
        ]
    }

    private func typeName() throws -> String {
        let typeNameFromInput = typeNameFromPuzzleTitle()
        print("typeName from input: \(typeNameFromInput)")

        guard Folder.current.containsSubfolder(at: solutionsPath) else {
            return typeNameFromInput
        }

        let solutionsFolder = try Folder.current.subfolder(at: solutionsPath)
        if let existingFile = solutionsFolder.files
            .first(where: { $0.nameExcludingExtension.hasPrefix(dayPrefix) })
        {
            let savedTypeName = String(existingFile.nameExcludingExtension.dropFirst(3))
            if savedTypeName != typeNameFromInput {
                print(
                    "\("Attention".bold.yellow) Found existing file \(existingFile.name.bold) with a different name",
                )
            }
            return savedTypeName
        }

        return typeNameFromInput
    }

    private func typeNameFromPuzzleTitle() -> String {
        puzzleTitle
            .flatMap {
                $0.trimmingCharacters(in: .whitespaces)
                    .replacingOccurrences(of: "'", with: "")
                    .split(whereSeparator: { !$0.isAlphanumeric })
            }
            .map { $0.upperFirst() }
            .joined()
    }
}

private extension Character {
    var isAlphanumeric: Bool { isLetter || isNumber }
}

private extension Substring {
    func upperFirst() -> Self {
        guard let first else { return self }
        return first.uppercased() + dropFirst()
    }
}
