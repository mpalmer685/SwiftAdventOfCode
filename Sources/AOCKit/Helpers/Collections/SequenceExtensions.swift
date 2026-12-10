public extension Sequence {
    func min(by keyPath: KeyPath<Element, some Comparable>) -> Self.Element? {
        self.min { first, second in
            first[keyPath: keyPath] < second[keyPath: keyPath]
        }
    }

    func min<N: Comparable>(of element: (Element) -> N) -> N? {
        var final: N?
        for i in self {
            let v = element(i)
            if let m = final {
                final = Swift.min(m, v)
            } else {
                final = v
            }
        }
        return final
    }

    @inlinable
    func max(by keyPath: KeyPath<Element, some Comparable>) -> Self.Element? {
        self.max { first, second in
            first[keyPath: keyPath] < second[keyPath: keyPath]
        }
    }

    @inlinable
    func max<N: Comparable>(of element: (Element) -> N) -> N? {
        var final: N?
        for i in self {
            let v = element(i)
            if let m = final {
                final = Swift.max(m, v)
            } else {
                final = v
            }
        }
        return final
    }

    func map<T: RawRepresentable>(as type: T.Type) -> [T] where T.RawValue == Element {
        compactMap(T.init(rawValue:))
    }

    func sorted(using getValue: (Element) -> some Comparable) -> [Element] {
        sorted(by: { l, r in
            getValue(l) < getValue(r)
        })
    }

    func sum<N: Numeric>(of element: (Element) -> N) -> N {
        var sum: N = 0
        for i in self {
            sum += element(i)
        }
        return sum
    }

    func product<N: Numeric>(of element: (Element) -> N) -> N {
        var prod: N = 1
        for i in self {
            prod *= element(i)
        }
        return prod
    }
}

public extension Sequence where Element: Equatable {
    func count(of element: Element) -> Int {
        count(where: { $0 == element })
    }
}

public extension Sequence where Element: Numeric {
    var sum: Element { reduce(0, +) }

    var product: Element { reduce(1, *) }
}
