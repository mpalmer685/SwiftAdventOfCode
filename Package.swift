// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import Foundation
import PackageDescription

let package = Package(
    name: "SwiftAdventOfCode",
    platforms: [.macOS(.v15)],
    products: [
        .library(
            name: "AOCKit",
            targets: ["AOCKit"],
        ),
        .library(
            name: "AdventOfCode2015",
            targets: ["AdventOfCode2015"],
        ),
        .library(
            name: "AdventOfCode2017",
            targets: ["AdventOfCode2017"],
        ),
        .library(
            name: "AdventOfCode2020",
            targets: ["AdventOfCode2020"],
        ),
        .library(
            name: "AdventOfCode2021",
            targets: ["AdventOfCode2021"],
        ),
        .library(
            name: "AdventOfCode2022",
            targets: ["AdventOfCode2022"],
        ),
        .library(
            name: "AdventOfCode2023",
            targets: ["AdventOfCode2023"],
        ),
        .library(
            name: "AdventOfCode2024",
            targets: ["AdventOfCode2024"],
        ),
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
        // Dependencies declare other packages that this package depends on.
        // .package(url: /* package url */, from: "1.0.0"),
        .package(url: "https://github.com/JohnSundell/Files", from: "4.0.0"),
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.0.0"),
        .package(url: "https://github.com/onevcat/Rainbow", from: "3.0.0"),
        .package(url: "https://github.com/kiliankoe/CLISpinner", from: "0.4.0"),
        .package(url: "https://github.com/JohnSundell/Codextended", from: "0.1.0"),
        .package(url: "https://github.com/apple/swift-algorithms", from: "1.0.0"),
        .package(url: "https://github.com/apple/swift-collections", from: "1.0.0"),
        .package(url: "https://github.com/mpalmer685/swift-ascii-table", exact: "0.2.0"),
        .package(url: "https://github.com/apple/swift-async-algorithms", from: "1.0.0"),
        .package(url: "https://github.com/pointfreeco/swift-parsing", from: "0.15.3"),
    ],
    targets: [
        .target(
            name: "AOCKit",
            dependencies: [
                .product(name: "Algorithms", package: "swift-algorithms"),
                .product(name: "AsyncAlgorithms", package: "swift-async-algorithms"),
                .product(name: "Collections", package: "swift-collections"),
                .product(name: "Files", package: "Files"),
                .product(name: "Parsing", package: "swift-parsing"),
            ],
        ),
        .testTarget(
            name: "AOCKitTests",
            dependencies: ["AOCKit"],
        ),
        .target(
            name: "AdventOfCode2015",
            dependencies: ["AOCKit"],
        ),
        .target(
            name: "AdventOfCode2017",
            dependencies: ["AOCKit"],
        ),
        .target(
            name: "AdventOfCode2020",
            dependencies: ["AOCKit"],
        ),
        .target(
            name: "AdventOfCode2021",
            dependencies: ["AOCKit"],
        ),
        .target(
            name: "AdventOfCode2022",
            dependencies: ["AOCKit"],
        ),
        .target(
            name: "AdventOfCode2023",
            dependencies: ["AOCKit"],
        ),
        .target(
            name: "AdventOfCode2024",
            dependencies: ["AOCKit"],
        ),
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
                "AdventOfCode2015",
                "AdventOfCode2017",
                "AdventOfCode2020",
                "AdventOfCode2021",
                "AdventOfCode2022",
                "AdventOfCode2023",
                "AdventOfCode2024",
                "AdventOfCode2025",
                "AdventOfCode2026",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "Codextended", package: "Codextended"),
                .product(name: "Files", package: "Files"),
                .product(name: "CLISpinner", package: "CLISpinner"),
                .product(name: "Rainbow", package: "Rainbow"),
                .product(name: "AsciiTable", package: "swift-ascii-table"),
            ],
        ),
    ],
)
