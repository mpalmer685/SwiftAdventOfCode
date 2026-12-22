// Line indices in comments are 0-based, matching `InsertionPoint.lineIndex`.

enum SourceTextFixture {
    static let package = """
    let package = Package(
        products: [
            .library(
                name: "AdventOfCode2025",
                targets: ["AdventOfCode2025"],
            ),
            .library(
                name: "AdventOfCode2026",
                targets: ["AdventOfCode2026"],
            ),
            .executable(
                name: "aoc",
                targets: ["aoc"],
            ),
        ],
        dependencies: [
            .package(url: "https://github.com/JohnSundell/Files", from: "4.0.0"),
        ],
        targets: [
            .target(
                name: "AdventOfCode2025",
                dependencies: ["AOCKit"],
            ),
            .target(
                name: "AdventOfCode2026",
                dependencies: ["AOCKit"],
            ),
            .executableTarget(
                name: "aoc",
                dependencies: [
                    "AOCKit",
                    "AdventOfCode2025",
                    "AdventOfCode2026",
                    .product(name: "Files", package: "Files"),
                ],
            ),
        ],
    )

    """
    // 1: products: [          14: ],  (products closing)
    // 10: .executable(
    // 15: dependencies: [      17: ],  (package dependencies closing)
    // 18: targets: [           36: ],  (targets closing)
    // 19: first .target(       23: second .target(
    // 27: .executableTarget(
    // 29: dependencies: [      34: ],  (aoc dependencies closing)
    // 32: "AdventOfCode2026",

    static let events = """
    struct AOCCommand {
        static let events: [AdventOfCodeEvent] = [
            aoc2025,
            aoc2026,
        ]
    }

    """

    static let emptyEvent = """
    import AOCKit

    public let aoc2027 = AdventOfCodeEvent(
        year: 2027,
        puzzles: [
        ],
    )

    """

    static let imports = """
    import AdventOfCode2025
    import AdventOfCode2026
    import AOCKit
    import ArgumentParser

    @main
    struct AOCCommand {}

    """

    static let smallPackage = """
    let package = Package(
        targets: [
            .target(
                name: "AdventOfCode2026",
                dependencies: ["AOCKit"],
            ),
            .executableTarget(
                name: "aoc",
            ),
        ],
    )

    """
}
