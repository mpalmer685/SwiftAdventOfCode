import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct AOCKitMacrosPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [TestCaseMacro.self]
}
