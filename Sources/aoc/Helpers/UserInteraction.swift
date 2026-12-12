import AppKit
import Rainbow

protocol UserInteraction {
    func confirm(_ question: String, default defaultAnswer: Bool) -> Bool
    func copyToClipboard(_ value: String)
}

extension UserInteraction {
    func confirm(_ question: String) -> Bool {
        confirm(question, default: true)
    }
}

struct TerminalInteraction: UserInteraction {
    func confirm(_ question: String, default defaultAnswer: Bool) -> Bool {
        let options = defaultAnswer ? "[Y/n]" : "[y/N]"
        while true {
            print(question, options.lightBlack, terminator: " ")
            guard let input = readLine() else { return false }
            switch input.lowercased() {
                case "": return defaultAnswer
                case "y", "yes": return true
                case "n", "no": return false
                default: continue
            }
        }
    }

    func copyToClipboard(_ value: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.declareTypes([.string], owner: nil)
        pasteboard.setString(value, forType: .string)
    }
}

struct NoUserInteraction: UserInteraction {
    func confirm(_ question: String, default defaultAnswer: Bool) -> Bool {
        print(question, "skipped: stdin is not a terminal")
        return false
    }

    func copyToClipboard(_: String) {}
}
