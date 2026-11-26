import AOCKit
import CryptoKit

struct TheIdealStockingStuffer: Puzzle {
    static let day = 4

    func part1(input: Input) async throws -> Int {
        lowestNumber(for: input.raw, leadingZeros: 5)
    }

    func part2(input: Input) async throws -> Int {
        lowestNumber(for: input.raw, leadingZeros: 6)
    }

    private func lowestNumber(for secretKey: String, leadingZeros: Int) -> Int {
        let lowestNumber = (1 ... 100_000_000).first { number in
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

extension TheIdealStockingStuffer: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("abcdef")).expects(part1: 609_043),
            .given(.raw("pqrstuv")).expects(part1: 1_048_970),
        ]
    }
}
