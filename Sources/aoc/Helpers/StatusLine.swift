import CLISpinner
import Rainbow

protocol StatusLine {
    func start()
    func succeed(text: String?)
    func fail(text: String?)
}

extension StatusLine {
    func fail() {
        fail(text: nil)
    }
}

extension Spinner: StatusLine {}

struct PlainStatusLine: StatusLine {
    let text: String

    func start() {}

    func succeed(text: String?) {
        print("✔".green, text ?? self.text)
    }

    func fail(text: String?) {
        print("✖".red, text ?? self.text)
    }
}
