import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct TestCaseMacro: ExtensionMacro {
    static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext,
    ) throws -> [ExtensionDeclSyntax] {
        let attributes = declaration.attributes.compactMap { element in
            if case let .attribute(attribute) = element,
               attribute.attributeName.trimmedDescription == node.attributeName.trimmedDescription
            {
                return attribute
            }
            return nil
        }

        guard let firstAttribute = attributes.first,
              node.matchesLocation(of: firstAttribute, in: context)
        else {
            return []
        }

        let hasConfig = attributes.contains(where: \.isTestCaseWithConfig)
        if hasConfig {
            let attributesWithoutConfig = attributes.filter { !$0.isTestCaseWithConfig }
            guard attributesWithoutConfig.isEmpty else {
                for attribute in attributesWithoutConfig {
                    context.diagnose(Diagnostic(
                        node: attribute,
                        message: MacroExpansionErrorMessage(
                            "@TestCase needs a config because another @TestCase on this struct has one",
                        ),
                    ))
                }
                return []
            }
        }

        let testCaseType = hasConfig
            ? "TestCaseWithConfig<Part1Result, Part2Result, Config>"
            : "TestCase<Part1Result, Part2Result>"

        let expectations = try attributes.map { try $0.testCase() }.joined(separator: "\n")

        return try [
            ExtensionDeclSyntax(
                """
                extension \(type.trimmed): TestablePuzzle\(raw: hasConfig ? "WithConfig" : "") {
                    var testCases: [\(raw: testCaseType)] {
                        [
                            \(raw: expectations)
                        ]
                    }
                }
                """,
            ),
        ]
    }
}

private extension AttributeSyntax {
    var isTestCaseWithConfig: Bool {
        guard case let .argumentList(arguments) = arguments else {
            return false
        }

        return arguments.contains { $0.label?.text == "config" }
    }

    func matchesLocation(of other: Self, in context: some MacroExpansionContext) -> Bool {
        guard let location = context.location(of: self),
              let otherLocation = context.location(of: other)
        else {
            return false
        }

        return "\(location.line):\(location.column)" == "\(otherLocation.line):\(otherLocation.column)"
    }

    func testCase() throws -> String {
        guard case let .argumentList(arguments) = arguments,
              let input = arguments.first(where: { $0.label == nil })?.expression
        else {
            throw MacroExpansionErrorMessage("@TestCase requires an input argument")
        }

        var givens: [CustomStringConvertible] = [input.trimmed]
        if let config = arguments.first(withName: "config")?.expression {
            givens.append("config: \(config.trimmed)")
        }

        var expectations: [String] = []
        if let part1 = arguments.first(withName: "part1")?.expression {
            expectations.append("part1: \(part1.trimmed)")
        }
        if let part2 = arguments.first(withName: "part2")?.expression {
            expectations.append("part2: \(part2.trimmed)")
        }

        return ".given(\(givens.map { String(describing: $0) }.joined(separator: ", "))).expects(\(expectations.joined(separator: ", "))),"
    }
}

private extension LabeledExprListSyntax {
    func first(withName name: String) -> LabeledExprSyntax? {
        first(where: { $0.label?.text == name })
    }
}
