import AOCKit

struct UnfathomableWorkshop: Puzzle {
    static let day = 12

    func part1(input: Input) async throws -> Int {
        let rooms = parseRooms(from: input)
        let startingCosts = rooms.reduce(into: [Character: CostTable]()) { costs, room in
            costs[room.id] = room.mundaneRoomCosts()
        }

        let finalCosts = (1 ... 8).reduce(startingCosts) { previousCosts, _ in
            rooms.reduce(into: [:]) { costs, room in
                costs[room.id] = room.recursiveRoomCosts(using: previousCosts)
            }
        }

        guard let root = rooms.first(where: { $0.id == "T" }) else {
            fatalError("No room T parsed")
        }

        return root.costToCross(using: finalCosts)
    }

    private func parseRooms(from input: Input) -> [Room] {
        let header = Parse {
            "Room \""
            CharacterSet.alphanumerics
            "\":"
        }

        let rooms = input.lineGroups(separatedBy: "\n\n\n")
        return rooms.map { lines in
            let sections = lines.split(whereSeparator: \.isEmpty)
            guard sections.count == 3 else { fatalError("Parsing error") }

            let headerSection = sections[0]
            guard let headerLine = headerSection.first else { fatalError("Parsing error") }
            guard let headerOutput = try? header.parse(headerLine.raw),
                  let roomId = headerOutput.first
            else {
                fatalError("Failed to parse \(headerLine.raw)")
            }

            let recursiveSection = sections[1]
            let recursiveRoom = Grid(recursiveSection.characters)

            let mundaneSection = sections[2]
            let mundaneRoom = Grid(data: mundaneSection.characters) { $0 == "." }

            return Room(id: roomId, recursiveRoom: recursiveRoom, mundaneRoom: mundaneRoom)
        }
    }
}

private struct Room {
    let id: Character
    let recursiveRoom: Grid<Character>
    let mundaneRoom: Grid<Bool>

    func mundaneRoomCosts() -> CostTable {
        let pathfinder = MundaneRoomPathfinder(room: mundaneRoom)

        var costs = CostTable(width: 4, height: 4)

        for combination in Wall.allCases.combinations(ofCount: 2) {
            let entryWall = combination[0]
            let exitWall = combination[1]

            let start = positionOfDoor(on: entryWall)
            let end = positionOfDoor(on: exitWall)

            let path = pathfinder.shortestPath(from: start, to: end)
            let cost = path.isEmpty ? nil : path.count

            costs[from: entryWall, to: exitWall] = cost
            costs[from: exitWall, to: entryWall] = cost
        }

        return costs
    }

    func recursiveRoomCosts(using costs: [Character: CostTable]) -> CostTable {
        let pathfinder = RecursiveRoomPathfinder(room: recursiveRoom, costs: costs)
        var nextCosts = CostTable(width: 4, height: 4)

        for combination in Wall.allCases.combinations(ofCount: 2) {
            let entryWall = combination[0]
            let exitWall = combination[1]

            let start = door(on: entryWall)
            let end = door(on: exitWall)

            let pathCost = pathfinder.costOfPath(from: start, to: end)
            let cost = pathCost == 0 ? nil : pathCost

            nextCosts[from: entryWall, to: exitWall] = cost
            nextCosts[from: exitWall, to: entryWall] = cost
        }

        return nextCosts
    }

    func costToCross(using costs: [Character: CostTable]) -> Int {
        let pathfinder = RecursiveRoomPathfinder(room: recursiveRoom, costs: costs)
        let start = door(on: .west)
        let end = door(on: .east)

        return pathfinder.costOfPath(from: start, to: end)
    }

    private func door(on wall: Wall) -> RecursiveRoomPathfinder.Door {
        .init(location: positionOfDoor(on: wall), wall: wall)
    }

    private func positionOfDoor(on wall: Wall) -> Point2D {
        switch wall {
            case .north: .init(mundaneRoom.width / 2, 0)
            case .south: .init(mundaneRoom.width / 2, mundaneRoom.height - 1)
            case .west: .init(0, mundaneRoom.height / 2)
            case .east: .init(mundaneRoom.width - 1, mundaneRoom.height / 2)
        }
    }
}

private struct MundaneRoomPathfinder: Graph {
    let room: Grid<Bool>

    func neighbors(of node: Point2D) -> [Point2D] {
        node.orthogonalNeighbors.filter { neighbor in
            room[safe: neighbor] == true
        }
    }
}

private struct RecursiveRoomPathfinder: WeightedGraph {
    let room: Grid<Character>
    let costs: [Character: CostTable]

    func neighbors(of node: Door) -> [(Door, Int)] {
        let roomId = room[node.location]
        guard let roomCosts = costs[roomId] else {
            fatalError("Did not calculate costs for room \(roomId)")
        }
        let neighborsInRoom = roomCosts.costs(from: node.wall).map { wall, cost in
            let door = Door(location: node.location, wall: wall)
            return (door, cost)
        }

        let adjacentDoor = node.adjacent
        guard room.contains(adjacentDoor.location) else {
            return neighborsInRoom
        }

        return neighborsInRoom + [(adjacentDoor, 1)]
    }

    struct Door: Hashable {
        let location: Point2D
        let wall: Wall

        var adjacent: Self {
            let neighbor = switch wall {
                case .north: location - .y
                case .south: location + .y
                case .east: location + .x
                case .west: location - .x
            }

            return .init(location: neighbor, wall: wall.opposite)
        }
    }
}

private enum Wall: Int, CaseIterable {
    case north, south, east, west

    var opposite: Self {
        switch self {
            case .north: .south
            case .south: .north
            case .east: .west
            case .west: .east
        }
    }
}

private struct CostTable {
    private var storage: [[Int?]]

    init(width: Int, height: Int, filledWith filler: Int? = nil) {
        let cells = Array(
            repeating: Array(repeating: filler, count: width),
            count: height,
        )
        self.init(cells)
    }

    init(_ values: [[Int?]]) {
        storage = values
    }

    subscript(from from: Wall, to to: Wall) -> Int? {
        get {
            storage[from.rawValue][to.rawValue]
        }
        set {
            storage[from.rawValue][to.rawValue] = newValue
        }
    }

    func costs(from: Wall) -> [(Wall, Int)] {
        Wall.allCases.compactMap { to in
            guard let cost = storage[from.rawValue][to.rawValue] else {
                return nil
            }
            return (to, cost)
        }
    }
}

extension UnfathomableWorkshop: TestablePuzzle {
    var testCases: [TestCase<Int, Int>] {
        [
            .given(.example).expects(part1: 19_472_200),
        ]
    }
}
