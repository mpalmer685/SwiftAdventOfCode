import ArgumentParser
import CLISpinner
import Rainbow

struct CreateDayCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "day",
        abstract: "Create a new Advent of Code solution",
    )
}
