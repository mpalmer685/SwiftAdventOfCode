public struct Rational: Hashable {
    public let numerator: Int
    public let denominator: Int

    public init(_ numerator: Int, _ denominator: Int) {
        precondition(denominator != 0, "Denominator must be nonzero")
        let divisor = numerator.gcd(with: denominator) * denominator.signum()
        self.numerator = numerator / divisor
        self.denominator = denominator / divisor
    }

    public init(_ value: Int) {
        numerator = value
        denominator = 1
    }

    public var integerValue: Int? { denominator == 1 ? numerator : nil }
}

extension Rational: Field {
    public init(integerLiteral value: Int) { self.init(value) }

    public static func + (lhs: Rational, rhs: Rational) -> Rational {
        Rational(
            lhs.numerator * rhs.denominator + rhs.numerator * lhs.denominator,
            lhs.denominator * rhs.denominator,
        )
    }

    public static func - (lhs: Rational, rhs: Rational) -> Rational {
        Rational(
            lhs.numerator * rhs.denominator - rhs.numerator * lhs.denominator,
            lhs.denominator * rhs.denominator,
        )
    }

    public static func * (lhs: Rational, rhs: Rational) -> Rational {
        Rational(lhs.numerator * rhs.numerator, lhs.denominator * rhs.denominator)
    }

    public static func / (lhs: Rational, rhs: Rational) -> Rational {
        Rational(lhs.numerator * rhs.denominator, lhs.denominator * rhs.numerator)
    }
}

extension Rational: Comparable {
    public static func < (lhs: Rational, rhs: Rational) -> Bool {
        lhs.numerator * rhs.denominator < rhs.numerator * lhs.denominator
    }
}

extension Rational: CustomStringConvertible {
    public var description: String {
        denominator == 1 ? "\(numerator)" : "\(numerator)/\(denominator)"
    }
}

private extension Int {
    func gcd(with other: Int) -> Int {
        other == 0 ? abs(self) : other.gcd(with: self % other)
    }
}

extension Sequence<Rational> {
    /// The values as `Int`s, or `nil` if any of them isn't a non-negative integer.
    var nonNegativeIntegers: [Int]? {
        var result: [Int] = []
        for value in self {
            guard let n = value.integerValue, n >= 0 else { return nil }
            result.append(n)
        }
        return result
    }
}
