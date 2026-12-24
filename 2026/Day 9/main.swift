//
//  main.swift
//  Day 9
//
//  Created by Lucas Kellar on 12/15/26.
//

import Foundation

let path = CommandLine.arguments[1]

let contents: String;
do {
    // Get the contents
    contents = try String(contentsOfFile: path, encoding: .utf8)
}
catch let error as NSError {
    print(error)
    abort()
}

var lines: [[Piece]] = contents
    .split(whereSeparator: \.isNewline)
    .map { Array($0).map { char in Piece(rawValue: char)! }}
let height = lines.count
let width = lines[0].count

enum Piece: Character {
    case obstruction = "#"
    case damaged = "."
    case vertical = "|"
    case horizontal = "-"
    case bottomRight = "F"
    case bottomLeft = "7"
    case topRight = "L"
    case topLeft = "J"
    
    var printCost: Int {
        switch self {
        case .vertical:
            return 2
        case .horizontal:
            return 3
        case .bottomRight:
            return 5
        case .bottomLeft:
            return 7
        case .topRight:
            return 11
        case .topLeft:
            return 13
        default:
            return 0
        }
    }
    
    func connectingDir(dir: Direction) -> Direction? {
        switch (dir, self) {
        case (.left, .topLeft),
            (.right, .topRight),
            (.down, .vertical):
            return .up
        case (.left, .bottomLeft),
            (.right, .bottomRight),
            (.up, .vertical):
            return .down
        case (.left, .horizontal),
            (.up, .topRight),
            (.down, .bottomRight):
            return .right
        case (.up, .topLeft),
            (.down, .bottomLeft),
            (.right, .horizontal):
            return .left
        default:
            print("Literally impossible for \(dir) \(self)")
            exit(1)
        }
    }
}

enum Direction: Comparable {
    case left
    case right
    case up
    case down
    
    var opposite: Direction {
        switch self {
        case .left:
            return .right
        case .up:
            return .down
        case .down:
            return .up
        case .right:
            return .left
        }
    }
}

let ALL_DIRECTIONS: [Direction] = [.left, .right, .up, .down]
func eligibleConnectableNeighbors(dir: Direction) -> [Piece] {
    switch dir {
    case .left:
        return [.damaged, .bottomRight, .topRight, .horizontal]
    case .right:
        return [.damaged, .bottomLeft, .topLeft, .horizontal]
    case .down:
        return [.damaged, .topRight, .topLeft, .vertical]
    case .up:
        return [.damaged, .bottomLeft, .bottomRight, .vertical]
    }
}

struct Coord: AdditiveArithmetic, CustomStringConvertible {
    var description: String {
        return "(\(self.x),\(self.y))"
    }
    
    static func + (lhs: Coord, rhs: Coord) -> Coord {
        return Coord(lhs.x + rhs.x, lhs.y + rhs.y)
    }
    
    static func - (lhs: Coord, rhs: Coord) -> Coord {
        return Coord(lhs.x - rhs.x, lhs.y - rhs.y)
    }
    
    static let zero = Coord(0,0)
    
    let x: Int
    let y: Int
    
    init(_ x: Int, _ y: Int) {
        self.x = x
        self.y = y
    }
    
    var inBounds: Bool {
        return self.x >= 0 && self.x < width && self.y < height && self.y >= 0
    }
    
    func getNeighbor(dir: Direction) -> Coord {
        switch dir {
        case .down:
            return self + Coord(0, 1)
        case .up:
            return self + Coord(0, -1)
        case .left:
            return self + Coord(-1, 0)
        case .right:
            return self + Coord(1, 0)
        }
    }
}

class Map: CustomStringConvertible {
    
    var lines: [[Piece]]
    
    init(lines: [[Piece]]) {
        self.lines = lines
    }
    
    func copy() -> Map {
        return Map(lines: self.lines)
    }
    
    func computeCost() -> Int {
        var total = 0
        for coord in AllCoords() {
            guard let piece = getPiece(at: coord) else {
                print("no piece at: \(coord)")
                exit(1)
            }
            let baseRate = 1 + coord.y + (coord.x * 1000)
            total += baseRate * piece.printCost
        }
        return total
    }
    
    // returns nil if out of bounds
    func getPiece(at: Coord) -> Piece? {
        guard at.inBounds else {
            return nil
        }
        return self.lines[at.y][at.x]
    }
    
    // returns how many stages and how many more damaged
    func fillInPieces() -> (Int, Int) {
        var changed = false
        var stage = 0
        var damaged = 0
        repeat {
            changed = false
            damaged = 0
            for coord in AllCoords() {
                guard getPiece(at: coord) == .damaged else {
                    continue
                }
                if let connectableNeighbors = getAllConnectableNeighbors(coord: coord)
                    .first(where: { $0.count == 2 }) {
                    self.lines[coord.y][coord.x] = determinePieceFromNeighbors(neighbors: (connectableNeighbors[0], connectableNeighbors[1]))!
                    changed = true
                } else {
                    damaged += 1
                }
            }
            stage += 1
        } while (changed == true)
        return (stage, damaged)
    }
    
    // returns neighbor directions that are either a . or pipe into them
    // first list is undamaged, second list is all including damaged
    func getAllConnectableNeighbors(coord: Coord) -> [[Direction]] {
        var allEligible: [Direction] = []
        var undamagedEligible: [Direction] = []
        for dir in ALL_DIRECTIONS {
            let neighbor = coord.getNeighbor(dir: dir)
            guard let piece = getPiece(at: neighbor) else {
                continue
            }
            if eligibleConnectableNeighbors(dir: dir).contains(piece) {
                allEligible.append(dir)
                if piece != .damaged {
                    undamagedEligible.append(dir)
                }
            }
        }
        return [undamagedEligible, allEligible]
    }
    
    var description: String {
        var output = ""
        for y in 0..<height {
            var line = ""
            for x in 0..<width {
                line += String(getPiece(at: Coord(x, y))?.rawValue ?? "?")
            }
            output += line
            if y < (height - 1) {
                output += "\n"
            }
        }
        return output
    }
    
    func getDamagedLocs() -> [Coord] {
        var output: [Coord] = []
        for coord in AllCoords() {
            if self.getPiece(at: coord) == Piece.damaged {
                output.append(coord)
            }
        }
        return output
    }
    
    func countUnobstructed() -> Int {
        var total = 0
        for coord in AllCoords() {
            if getPiece(at: coord) != .obstruction {
                total += 1
            }
        }
        return total
    }
    
    func subLoopPresent(startFrom: Coord) -> Bool {
        let startingNeighbors = getAllConnectableNeighbors(coord: startFrom)
        guard startingNeighbors[0].count == 2 else {
            return false
        }
        
        var next = startFrom.getNeighbor(dir: startingNeighbors[0][0])
        var nextDirection = startingNeighbors[0][0]
        var seenCount = 1
        while next != startFrom {
            let neighbors = getAllConnectableNeighbors(coord: next)[0]
            guard neighbors.count == 2 else {
                // disconnected so no loop
                return false
            }
            let otherDirection = neighbors.filter { $0 != nextDirection.opposite }
            guard otherDirection.count == 1 else {
                print("multiple other directions at \(next)")
                exit(1)
            }
            nextDirection = otherDirection[0]
            next = next.getNeighbor(dir: nextDirection)
            seenCount += 1
        }
        
        return self.countUnobstructed() != seenCount
    }
    
    // returns a map with a guess that didn't create a closed loop where the other guess WOULD create a closed loop
    // only ifnds one with TWO options
    func guessADamagedLoc() {
        let damagedLocs = self.getDamagedLocs()
        for loc in damagedLocs {
            // get all potential connections even damaged
            let neighbors = self.getAllConnectableNeighbors(coord: loc)
            let undamagedNeighbors = neighbors[0]
            let allNeighbors = neighbors[1]
            // should be 3, two other choices
            guard allNeighbors.count == 3 && undamagedNeighbors.count == 1 else {
                continue
            }
            let knownNeighbor = undamagedNeighbors[0]
            var createsSubloop: [Direction] = []
            for potentialNeighbor in allNeighbors {
                guard potentialNeighbor != knownNeighbor else {
                    continue
                }
                guard let connectingPiece = determinePieceFromNeighbors(neighbors: (knownNeighbor, potentialNeighbor)) else {
                    continue
                }
                let changedMap = self.copy()
                changedMap.lines[loc.y][loc.x] = connectingPiece
                
                let _ = changedMap.fillInPieces()
                if changedMap.subLoopPresent(startFrom: loc) {
                    createsSubloop.append(potentialNeighbor)
                }
            }
            // if exactly ONE that creates a subloop
            if createsSubloop.count == 1 {
                let correctNeighbor = allNeighbors.first { 
                    !createsSubloop.contains($0) && knownNeighbor != $0
                }!
                let connectingPiece = determinePieceFromNeighbors(neighbors: (knownNeighbor, correctNeighbor))!
                self.lines[loc.y][loc.x] = connectingPiece
                let res = self.fillInPieces()
                if res.1 == 0 {
                    print("Completed filling in at \(loc) in \(res.0) stages")
                    print("Part 2 Total Print Cost: \(computeCost())")
                    exit(0)
                }
                return 
            }
        }
        print("could not find a damaged loc to repair")
        exit(1)
    }
}

struct AllCoords: Sequence, IteratorProtocol {
    var y = 0
    var x = 0
    
    mutating func next() -> Coord? {
        if x >= width {
            y += 1
            x = 0
        }
        defer {
            x += 1
        }
        guard y < height else {
            return nil
        }
        return Coord(x, y)
    }
}

func determinePieceFromNeighbors(neighbors: (Direction, Direction)) -> Piece? {
    switch neighbors {
    case (.left, .right),
        (.right, .left):
        return .horizontal
    case (.left, .up),
        (.up, .left):
        return .topLeft
    case (.left, .down),
        (.down, .left):
        return .bottomLeft
    case (.right, .up),
        (.up, .right):
        return .topRight
    case (.right, .down),
        (.down, .right):
        return .bottomRight
    case (.up, .down),
        (.down, .up):
        return .vertical
    default:
        return nil
    }
}

var sourceMap = Map(lines: lines)

let damagedLocs = sourceMap.getDamagedLocs()

print("Filling in known pieces")
print("Stages Required + Damaged Left: \(sourceMap.fillInPieces())")
print("Part 1 Total Print Cost: \(sourceMap.computeCost())")

while true {
    sourceMap.guessADamagedLoc()
}
