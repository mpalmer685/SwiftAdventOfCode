public protocol WeightedGraph {
    associatedtype Node: Hashable
    associatedtype Cost: Numeric & Comparable = Int

    func neighbors(of node: Node) -> [(Node, Cost)]
}

public extension WeightedGraph {
    @usableFromInline
    internal typealias Path = PathNode<Node, Cost>

    @inlinable
    @discardableResult
    internal func traverse(
        from start: Node,
        until goalReached: (Node) -> Bool,
        estimateRemainingCost: (Node) -> Cost,
    ) -> (Path?, [Node: Path]) {
        let startSegment = Path(start)

        var frontier = Heap<Path>()
        frontier.insert(startSegment)

        var explored: [Node: Path] = [:]
        explored[start] = startSegment

        while let current = frontier.popMin() {
            let node = current.value

            if goalReached(node) {
                return (current, explored)
            }

            for (next, cost) in neighbors(of: node) {
                let path = Path(
                    next,
                    moveCost: cost,
                    estimatedRemainingCost: estimateRemainingCost(next),
                    parent: current,
                )

                if let bestPath = explored[next], bestPath.costFromStart <= path.costFromStart {
                    continue
                }

                explored[next] = path
                frontier.insert(path)
            }
        }

        return (nil, explored)
    }

    @inlinable
    func shortestPath(
        from start: Node,
        until goalReached: (Node) -> Bool,
        estimateRemainingCost: (Node) -> Cost = { _ in 0 },
    ) -> [Node] {
        let (bestPath, _) = traverse(
            from: start,
            until: goalReached,
            estimateRemainingCost: estimateRemainingCost,
        )
        guard let bestPath else { return [] }
        return bestPath.path
    }

    @inlinable
    func shortestPath(
        from start: Node,
        to end: Node,
        estimateRemainingCost: (Node) -> Cost = { _ in 0 },
    ) -> [Node] {
        shortestPath(
            from: start,
            until: { $0 == end },
            estimateRemainingCost: estimateRemainingCost,
        )
    }

    @inlinable
    func costOfPath(
        from start: Node,
        until goalReached: (Node) -> Bool,
        estimateRemainingCost: (Node) -> Cost = { _ in 0 },
    ) -> Cost {
        let (bestPath, _) = traverse(
            from: start,
            until: goalReached,
            estimateRemainingCost: estimateRemainingCost,
        )
        guard let bestPath else { return 0 }
        return bestPath.costFromStart
    }

    @inlinable
    func costOfPath(
        from start: Node,
        to end: Node,
        estimateRemainingCost: (Node) -> Cost = { _ in 0 },
    ) -> Cost {
        costOfPath(from: start, until: { $0 == end }, estimateRemainingCost: estimateRemainingCost)
    }

    @inlinable
    func nodesAccessible(from start: Node, until goalReached: (Node) -> Bool = { _ in
        false
    }) -> [Node: Cost] {
        let (_, explored) = traverse(
            from: start,
            until: goalReached,
            estimateRemainingCost: { _ in 0 },
        )
        return explored.mapValues(\.costFromStart)
    }
}

@usableFromInline
final class PathNode<Value: Hashable, Cost: Numeric & Comparable>: LinkedPath, Comparable {
    @usableFromInline let value: Value
    @usableFromInline let costFromStart: Cost
    let estimatedRemainingCost: Cost
    @usableFromInline let parent: PathNode?

    @usableFromInline
    init(_ value: Value) {
        self.value = value
        costFromStart = 0
        estimatedRemainingCost = 0
        parent = nil
    }

    @usableFromInline
    init(_ value: Value, moveCost: Cost, estimatedRemainingCost: Cost, parent: PathNode) {
        self.value = value
        self.parent = parent
        costFromStart = parent.costFromStart + moveCost
        self.estimatedRemainingCost = estimatedRemainingCost
    }

    @usableFromInline
    static func < (lhs: PathNode, rhs: PathNode) -> Bool {
        lhs.costFromStart + lhs.estimatedRemainingCost < rhs.costFromStart + rhs
            .estimatedRemainingCost
    }
}
