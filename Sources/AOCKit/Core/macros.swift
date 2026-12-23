@attached(extension, conformances: TestablePuzzle, names: named(testCases))
public macro TestCase<Part1Result: CustomStringConvertible, Part2Result: CustomStringConvertible>(
    _ input: InputSource,
    part1: Part1Result,
    part2: Part2Result,
) = #externalMacro(
    module: "AOCKitMacros",
    type: "TestCaseMacro",
)

@attached(extension, conformances: TestablePuzzle, names: named(testCases))
public macro TestCase<Part1Result: CustomStringConvertible>(
    _ input: InputSource,
    part1: Part1Result,
) = #externalMacro(
    module: "AOCKitMacros",
    type: "TestCaseMacro",
)

@attached(extension, conformances: TestablePuzzle, names: named(testCases))
public macro TestCase<Part2Result: CustomStringConvertible>(
    _ input: InputSource,
    part2: Part2Result,
) = #externalMacro(
    module: "AOCKitMacros",
    type: "TestCaseMacro",
)

@attached(extension, conformances: TestablePuzzleWithConfig, names: named(testCases))
public macro TestCase<
    Config,
    Part1Result: CustomStringConvertible,
    Part2Result: CustomStringConvertible,
>(
    _ input: InputSource,
    config: Config,
    part1: Part1Result,
    part2: Part2Result,
) = #externalMacro(
    module: "AOCKitMacros",
    type: "TestCaseMacro",
)

@attached(extension, conformances: TestablePuzzleWithConfig, names: named(testCases))
public macro TestCase<Config, Part1Result: CustomStringConvertible>(
    _ input: InputSource,
    config: Config,
    part1: Part1Result,
) = #externalMacro(
    module: "AOCKitMacros",
    type: "TestCaseMacro",
)

@attached(extension, conformances: TestablePuzzleWithConfig, names: named(testCases))
public macro TestCase<Config, Part2Result: CustomStringConvertible>(
    _ input: InputSource,
    config: Config,
    part2: Part2Result,
) = #externalMacro(
    module: "AOCKitMacros",
    type: "TestCaseMacro",
)
