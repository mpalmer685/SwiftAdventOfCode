public protocol Graph {
    associatedtype Node: Hashable

    func neighbors(of node: Node) -> [Node]
}

public extension Graph {
    @inlinable
    @discardableResult
    func depthFirstTraverse(
        from start: Node,
        visitor: (Node) -> Void = { _ in },
        until goalReached: (Node) -> Bool = { _ in false },
    ) -> [Node] {
        var frontier = Stack<Path<Node>>()
        frontier.push(Path(start))

        var explored = Set<Node>()
        explored.insert(start)

        while let current = frontier.pop() {
            let node = current.value
            visitor(node)

            if goalReached(node) {
                return current.path
            }

            for next in neighbors(of: node) where !explored.contains(next) {
                frontier.push(Path(next, parent: current))
                explored.insert(next)
            }
        }

        return []
    }

    @inlinable
    @discardableResult
    internal func breadthFirstTraverse(
        from start: Node,
        visitor: (Path<Node>) -> Void,
        until goalReached: (Node) -> Bool,
    ) -> [Node] {
        var frontier = Queue<Path<Node>>()
        frontier.push(Path(start))

        var explored = Set<Node>()
        explored.insert(start)

        while let current = frontier.pop() {
            visitor(current)
            let node = current.value

            if goalReached(node) {
                return current.path
            }

            for next in neighbors(of: node) where !explored.contains(next) {
                frontier.push(Path(next, parent: current))
                explored.insert(next)
            }
        }

        return []
    }

    @inlinable
    @discardableResult
    func breadthFirstTraverse(
        from start: Node,
        visitor: (Node) -> Void = { _ in },
        until goalReached: (Node) -> Bool = { _ in false },
    ) -> [Node] {
        breadthFirstTraverse(from: start, visitor: { visitor($0.value) }, until: goalReached)
    }

    @inlinable
    func shortestPath(from start: Node, until goalReached: (Node) -> Bool) -> [Node] {
        breadthFirstTraverse(from: start, until: goalReached)
    }

    @inlinable
    func shortestPath(from start: Node, to end: Node) -> [Node] {
        breadthFirstTraverse(from: start, until: { $0 == end })
    }

    @inlinable
    func nodesAccessible(from start: Node) -> [Node: Int] {
        var nodesAccessible: [Node: Int] = [:]
        breadthFirstTraverse(
            from: start,
            visitor: { p in nodesAccessible[p.value] = p.path.count },
            until: { _ in false },
        )
        return nodesAccessible
    }

    @inlinable
    func furthestNode(from start: Node) -> (node: Node, distance: Int) {
        var pair = (start, 0)
        breadthFirstTraverse(
            from: start,
            visitor: { p in pair = (p.value, p.path.count) },
            until: { _ in false },
        )
        return pair
    }

    @inlinable
    func countPaths(from start: Node, to end: Node) -> Int {
        // need to memoize paths to avoid exponential blowup
        var memoizedPaths: [Node: Int] = [:]
        func countPathsHelper(from node: Node) -> Int {
            if let memoized = memoizedPaths[node] {
                return memoized
            }
            if node == end {
                return 1
            }
            let pathCount = neighbors(of: node).reduce(0) { $0 + countPathsHelper(from: $1) }
            memoizedPaths[node] = pathCount
            return pathCount
        }
        return countPathsHelper(from: start)
    }
}

public extension Graph {
    @inlinable
    func shortestPath(
        from start: Node,
        until goalReached: (Node) -> Bool,
        estimateRemainingCost: (Node) -> Int,
    ) -> [Node] {
        WeightedGraphAdapter<Node>(determineNeighbors: neighbors(of:)).shortestPath(
            from: start,
            until: goalReached,
            estimateRemainingCost: estimateRemainingCost,
        )
    }

    @inlinable
    func shortestPath(
        from start: Node,
        to end: Node,
        estimateRemainingCost: (Node) -> Int,
    ) -> [Node] {
        WeightedGraphAdapter<Node>(determineNeighbors: neighbors(of:)).shortestPath(
            from: start,
            to: end,
            estimateRemainingCost: estimateRemainingCost,
        )
    }
}

@usableFromInline
struct WeightedGraphAdapter<Node: Hashable>: WeightedGraph {
    @usableFromInline let determineNeighbors: (Node) -> [Node]

    @usableFromInline
    init(determineNeighbors: @escaping (Node) -> [Node]) {
        self.determineNeighbors = determineNeighbors
    }

    @inlinable
    func neighbors(of node: Node) -> [(Node, Int)] {
        let neighbors = determineNeighbors(node)
        return neighbors.map { ($0, 1) }
    }
}

@usableFromInline final class Path<Value: Hashable>: LinkedPath {
    @usableFromInline let value: Value
    @usableFromInline let parent: Path<Value>?

    @usableFromInline
    init(_ value: Value, parent: Path<Value>? = nil) {
        self.value = value
        self.parent = parent
    }
}
