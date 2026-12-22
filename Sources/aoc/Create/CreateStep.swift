import Files
import Foundation

protocol CreateStep {
    var summary: String { get }
    func perform(in root: Folder, dryRun: Bool) throws -> StepOutcome
}

enum StepOutcome {
    case created, inserted, skipped

    func label(dryRun: Bool) -> String {
        switch self {
            case .created: dryRun ? "will create" : "created"
            case .inserted: dryRun ? "will insert" : "inserted"
            case .skipped: "skipped (already present)"
        }
    }
}

protocol CreateFileStep: CreateStep {
    var pathFromRoot: String { get }
    var content: String { get }
}

extension CreateFileStep {
    var summary: String { "Create file \(pathFromRoot)" }

    func perform(in root: Folder, dryRun: Bool) throws -> StepOutcome {
        if root.containsFile(at: pathFromRoot) {
            return .skipped
        }
        if dryRun {
            return .created
        }

        try root.createFile(at: pathFromRoot, contents: Data(content.utf8))
        return .created
    }
}

protocol EditFileStep: CreateStep {
    var pathFromRoot: String { get }

    func isPresent(in source: SourceText) throws -> Bool

    func applied(to source: SourceText) throws -> SourceText
}

extension EditFileStep {
    func perform(in root: Folder, dryRun: Bool) throws -> StepOutcome {
        let file = try root.file(at: pathFromRoot)
        let source = try SourceText(file.readAsString(), path: file.name)
        if try isPresent(in: source) {
            return .skipped
        }
        if dryRun {
            return .inserted
        }

        let edited = try applied(to: source)
        try file.write(edited.text)
        return .inserted
    }
}
