/// A number system where you can add, subtract, multiply and divide.
public protocol Field: AdditiveArithmetic, ExpressibleByIntegerLiteral {
    init(_ value: Int)
    static func * (lhs: Self, rhs: Self) -> Self
    static func / (lhs: Self, rhs: Self) -> Self
}

public extension Field {
    var isZero: Bool { self == .zero }
    static prefix func - (operand: Self) -> Self { .zero - operand }
    static func *= (lhs: inout Self, rhs: Self) { lhs = lhs * rhs }
}
