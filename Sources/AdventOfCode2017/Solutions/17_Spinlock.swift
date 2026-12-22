import AOCKit

struct Spinlock: Puzzle {
    static let day = 17

    func part1(input: Input) async throws -> Int {
        var buffer = CircularBuffer(stepSize: input.integer!)
        var observer: any CycleObserver = CircularBufferObserver()
        for _ in 0 ..< 2017 {
            buffer.cycle(with: &observer)
        }
        return observer.value
    }

    func part2(input: Input) async throws -> Int {
        var buffer = CircularBuffer(stepSize: input.integer!)
        var observer: any CycleObserver = ZeroIndexObserver()
        for _ in 0 ..< 50_000_000 {
            buffer.cycle(with: &observer)
        }
        return observer.value
    }
}

private struct CircularBuffer {
    let stepSize: Int

    private var current = 0
    private var lastInserted = 0

    mutating func cycle(with observer: inout CycleObserver) {
        let nextInsert = lastInserted + 1
        let insertAt = (current + stepSize + 1) % nextInsert
        observer.insert(nextInsert, at: insertAt)
        current = insertAt
        lastInserted = nextInsert
    }
}

private protocol CycleObserver {
    var value: Int { get }
    mutating func insert(_ nextValue: Int, at position: Int)
}

private struct CircularBufferObserver: CycleObserver {
    var value = 0

    private var storage = [0]

    mutating func insert(_ nextValue: Int, at position: Int) {
        storage.insert(nextValue, at: position)
        value = storage[position + 1 % nextValue]
    }
}

private struct ZeroIndexObserver: CycleObserver {
    var value = 0

    mutating func insert(_ nextValue: Int, at position: Int) {
        if position == 0 {
            value = nextValue
        }
    }
}

extension Spinlock: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.raw("3")).expects(part1: 638),
        ]
    }
}
