/// Integers mod 2: addition is XOR, multiplication is AND.
public struct GF2: Hashable {
    var bit: Bool
}

extension GF2: Field {
    public init(_ value: Int) { bit = value & 1 == 1 }
    public init(integerLiteral value: Int) { self.init(value) }

    public static func + (lhs: GF2, rhs: GF2) -> GF2 { GF2(bit: lhs.bit != rhs.bit) }
    public static func - (lhs: GF2, rhs: GF2) -> GF2 { lhs + rhs }
    public static func * (lhs: GF2, rhs: GF2) -> GF2 { GF2(bit: lhs.bit && rhs.bit) }
    public static func / (lhs: GF2, rhs: GF2) -> GF2 {
        precondition(rhs.bit, "Division by zero")
        return lhs
    }
}

extension GF2: CustomStringConvertible {
    public var description: String { bit ? "1" : "0" }
}
