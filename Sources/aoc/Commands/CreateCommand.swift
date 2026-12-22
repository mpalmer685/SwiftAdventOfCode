import ArgumentParser

struct CreateCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "create",
        subcommands: [CreateDayCommand.self, CreateEventCommand.self],
        defaultSubcommand: CreateDayCommand.self,
        aliases: ["new"],
    )
}
