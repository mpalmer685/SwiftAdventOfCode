public struct Matrix<Element: Field>: Equatable {
    let rows: Int
    let columns: Int
    private var storage: [Element]

    public init(_ elements: [[Element]]) {
        let width = elements.first?.count ?? 0
        precondition(
            elements.allSatisfy { $0.count == width },
            "All rows must have the same length",
        )
        rows = elements.count
        columns = width
        storage = elements.flatMap(\.self)
    }

    public init(integers: [[Int]]) {
        self.init(integers.map { $0.map { Element($0) } })
    }

    public subscript(row: Int, column: Int) -> Element {
        get { storage[row * columns + column] }
        set { storage[row * columns + column] = newValue }
    }

    public func row(_ index: Int) -> ArraySlice<Element> {
        storage[index * columns ..< (index + 1) * columns]
    }

    public func appending(column: [Element]) -> Matrix {
        precondition(column.count == rows, "Column length must match row count")
        return Matrix((0 ..< rows).map { Array(row($0)) + [column[$0]] })
    }
}

extension Matrix: ExpressibleByArrayLiteral {
    public init(arrayLiteral rows: [Element]...) { self.init(rows) }
}

extension Matrix: CustomStringConvertible where Element: CustomStringConvertible {
    public var description: String {
        (0 ..< rows)
            .map { row($0).map(\.description).joined(separator: "\t") }
            .joined(separator: "\n")
    }
}

// MARK: Row operations

public extension Matrix {
    mutating func swapRows(_ a: Int, _ b: Int) {
        guard a != b else { return }
        for column in 0 ..< columns {
            storage.swapAt(a * columns + column, b * columns + column)
        }
    }

    mutating func scaleRow(_ row: Int, by factor: Element) {
        for column in 0 ..< columns {
            self[row, column] *= factor
        }
    }

    mutating func addRow(_ source: Int, scaledBy factor: Element, to target: Int) {
        for column in 0 ..< columns {
            let delta = factor * self[source, column]
            self[target, column] += delta
        }
    }

    /// Reduces the matrix to reduced row echelon form in place.
    ///
    /// - Parameter pivotLimit: Only the first `pivotLimit` columns are used as
    ///   pivots. Pass the variable count when the last column is a right-hand side.
    /// - Returns: The pivot column of each nonzero row, top to bottom.
    @discardableResult
    mutating func rowReduce(pivotLimit: Int? = nil) -> [Int] {
        var pivots: [Int] = []

        for column in 0 ..< (pivotLimit ?? columns) where pivots.count < rows {
            let current = pivots.count
            guard let found = (current ..< rows).first(where: { !self[$0, column].isZero }) else {
                continue
            }

            swapRows(current, found)
            scaleRow(current, by: 1 / self[current, column])

            for other in 0 ..< rows where other != current && !self[other, column].isZero {
                addRow(current, scaledBy: -self[other, column], to: other)
            }
            pivots.append(column)
        }
        return pivots
    }
}

// MARK: - Solving

/// The result of solving a linear system.
public enum Solution<F: Field> {
    case noSolution
    case unique([F])
    case infinitelyMany(SolutionSpace<F>)

    var uniqueSolution: [F]? {
        switch self {
            case let .unique(x): x
            default: nil
        }
    }

    /// Every solution where each free variable takes a value in `range`.
    /// That's nothing for `.noSolution` and exactly one value for `.unique`.
    func solutions(freeValuesIn range: ClosedRange<Int>) -> some Sequence<[F]> {
        let space: SolutionSpace<F>? = switch self {
            case .noSolution: nil
            case let .unique(x): SolutionSpace(particular: x, freeVariables: [], nullspaceBasis: [])
            case let .infinitelyMany(space): space
        }
        return [space].compactMap(\.self).lazy.flatMap { $0.solutions(freeValuesIn: range) }
    }
}

/// Every solution of the system: `particular` plus any combination of `nullspaceBasis`.
public struct SolutionSpace<F: Field> {
    let particular: [F]
    let freeVariables: [Int]
    let nullspaceBasis: [[F]]

    /// The solution you get by giving the free variables these values, in order.
    func solution(free values: [F]) -> [F] {
        precondition(values.count == freeVariables.count, "Need one value per free variable")
        return zip(values, nullspaceBasis).reduce(into: particular) { x, term in
            let (t, direction) = term
            for i in x.indices {
                x[i] += t * direction[i]
            }
        }
    }

    /// Every solution where each free variable takes a value in `range`.
    func solutions(freeValuesIn range: ClosedRange<Int>) -> some Sequence<[F]> {
        let first = Array(repeating: range.lowerBound, count: freeVariables.count)

        let assignments = sequence(state: Optional(first)) { (state: inout [Int]?) -> [Int]? in
            guard let current = state else { return nil }
            var next = current
            if let i = next.firstIndex(where: { $0 < range.upperBound }) {
                next[i] += 1
                next.replaceSubrange(..<i, with: repeatElement(range.lowerBound, count: i))
                state = next
            } else {
                state = nil
            }
            return current
        }

        return assignments.lazy.map { solution(free: $0.map { F($0) }) }
    }
}

public extension Matrix {
    /// Solves a system written as an augmented matrix: each row is
    /// `[a₁, a₂, …, aₙ, b]`, with the right-hand side in the last column.
    func solveAugmented() -> Solution<Element> {
        precondition(columns > 0, "An augmented matrix needs at least a right-hand-side column")
        let variables = columns - 1

        var reduced = self
        let pivots = reduced.rowReduce(pivotLimit: variables)

        // Any leftover row now reads 0 = b; a nonzero b means no solution.
        guard (pivots.count ..< rows).allSatisfy({ reduced[$0, variables].isZero }) else {
            return .noSolution
        }

        var particular = [Element](repeating: .zero, count: variables)
        for (row, column) in pivots.enumerated() {
            particular[column] = reduced[row, variables]
        }

        let free = (0 ..< variables).filter { !pivots.contains($0) }
        guard !free.isEmpty else { return .unique(particular) }

        let basis = free.map { freeColumn -> [Element] in
            var direction = [Element](repeating: .zero, count: variables)
            direction[freeColumn] = 1
            for (row, column) in pivots.enumerated() {
                direction[column] = -reduced[row, freeColumn]
            }
            return direction
        }

        return .infinitelyMany(
            SolutionSpace(particular: particular, freeVariables: free, nullspaceBasis: basis),
        )
    }

    /// Solves `self · x = b`.
    func solve(_ b: [Element]) -> Solution<Element> {
        appending(column: b).solveAugmented()
    }
}

// MARK: - Single variables

/// What a solved system says about one variable.
public enum VariableValue<F: Field> {
    /// The system contradicts itself, so no variable has a value.
    case noSolution
    /// Every solution gives the variable this value.
    case determined(F)
    /// Different solutions give the variable different values.
    case undetermined
}

public extension Solution {
    /// The value of the variable in column `index`, if every solution agrees on it.
    func value(ofVariable index: Int) -> VariableValue<F> {
        switch self {
            case .noSolution:
                .noSolution
            case let .unique(x):
                .determined(x[index])
            case let .infinitelyMany(space):
                space.nullspaceBasis.allSatisfy { $0[index].isZero }
                    ? .determined(space.particular[index])
                    : .undetermined
        }
    }
}
