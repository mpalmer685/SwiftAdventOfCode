import AOCKit
import CryptoKit

struct TheIdealStockingStuffer: Puzzle {
    static let day = 4

    func part1(input: Input) async throws -> Int {
        await lowestNumber(for: input.raw, leadingZeros: 5)
    }

    func part2(input: Input) async throws -> Int {
        await lowestNumber(for: input.raw, leadingZeros: 6)
    }

    private func lowestNumber(for secretKey: String, leadingZeros: Int) async -> Int {
        let lowestNumber = await (1 ... 100_000_000).concurrentFirst { number in
            leadingZerosInMD5Hash(of: "\(secretKey)\(number)") >= leadingZeros
        }
        guard let lowestNumber else {
            fatalError("No solution found")
        }
        return lowestNumber
    }
}

private func leadingZerosInMD5Hash(of string: String) -> Int {
    let digest = Insecure.MD5.hash(data: Data(string.utf8))
    let leadingDoubleZeros = digest.prefix { $0 == 0 }.count
    let followingByte = digest.dropFirst(leadingDoubleZeros).lazy.map(\.self).first!
    let leadingSingleZero = followingByte < 0x10 ? 1 : 0
    return leadingDoubleZeros * 2 + leadingSingleZero
}

private extension ClosedRange<Int> {
    func concurrentFirst(
        withPriority priority: TaskPriority? = nil,
        where predicate: @Sendable @escaping (Element) -> Bool,
    ) async -> Element? {
        let batchSize = 120_000
        let iterationCount = 10000
        for i in stride(from: 0, to: count, by: batchSize) {
            let batchStart = index(startIndex, offsetBy: i)
            let batchEnd = Swift.min(index(batchStart, offsetBy: batchSize), endIndex)
            let chunks = self[batchStart ..< batchEnd].chunks(ofCount: iterationCount)
            let results = await chunks.concurrentFlatMap { chunk in
                chunk.map(predicate)
            }

            if let resultIndex = results.firstIndex(of: true) {
                return self[index(startIndex, offsetBy: i + resultIndex)]
            }
        }
        return nil
    }
}

extension TheIdealStockingStuffer: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("abcdef")).expects(part1: 609_043),
            .given(.raw("pqrstuv")).expects(part1: 1_048_970),
        ]
    }
}
