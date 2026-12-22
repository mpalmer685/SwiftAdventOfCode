import ArgumentParser
import CLISpinner
import Rainbow

struct CreateEventCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "event",
        abstract: "Create a new Advent of Code event",
    )

    @Option(name: .long)
    var year: Int

    @Flag(name: .long)
    var dryRun = false

    private var moduleName: String { "AdventOfCode\(year)" }

    func validate() throws {
        if year < 2015 {
            throw ValidationError("Invalid year \(year)")
        }
    }

    func run() throws {
        for step in steps() {
            let outcome = try step.perform(in: .current, dryRun: dryRun)
            print("\(outcome.label(dryRun: dryRun)) \(step.summary)")
        }
    }

    private func steps() -> [any CreateStep] {
        [
            CreateEventFile(year: year),
            AddPackageTarget(moduleName: moduleName),
            AddPackageProduct(moduleName: moduleName),
            AddExecutableDependency(moduleName: moduleName),
            AddEventImport(moduleName: moduleName),
            AddEvent(year: year),
        ]
    }
}
