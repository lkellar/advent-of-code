//
//  main.swift
//  Day 10
//
//  Created by Lucas Kellar on 12/23/26.
//

import Foundation
import DequeModule
import HeapModule

let path = CommandLine.arguments[1]

var PART_TWO = false
if CommandLine.arguments.contains("two") {
    PART_TWO = true
}

let contents: String;
do {
    // Get the contents
    contents = try String(contentsOfFile: path, encoding: .utf8)
}
catch let error as NSError {
    print(error)
    abort()
}

var regions: [Region] = contents.split(separator: "\n\n").map { region in
    String(region)
    .split(whereSeparator: \.isNewline)
    .map { line in
        Array(line).map { Piece(rawValue: $0)! }
    }
}.map { Region(lines: $0) }

enum Piece: Character {
    case path = "."
    case crystal = "#"
    case robot = "@"
    case shelter = "S"
}

enum Direction {
    case left
    case right
    case up
    case down
}

let ALL_DIRECTIONS: [Direction] = [.left, .right, .up, .down]

struct Coord: AdditiveArithmetic, CustomStringConvertible, Hashable {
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
    
    func allNeighbors() -> [Coord] {
        return ALL_DIRECTIONS.map { getNeighbor(dir: $0) }
    }
}

struct AllCoords: Sequence, IteratorProtocol {
    var y = 0
    var x = 0
    let height: Int
    let width: Int
    
    init(height: Int, width: Int) {
        self.height = height
        self.width = width
    }
    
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

struct CoordPair: Hashable {
    let from: Coord
    let to: Coord
}

struct Region {
    let lines: [[Piece]]
    let shelters: [Coord]
    let height: Int
    let width: Int
    lazy var distanceFromShelters: [[Int?]] = {
        self.shelters.map { findDistancesFromPoint(from: $0, to: Array(self.allCoords())) }
    }()
    
    init(lines: [[Piece]]) {
        self.lines = lines
        self.height = lines.count
        self.width = lines[0].count
        self.shelters = AllCoords(height: self.height, width: self.width).filter {
            lines[$0.y][$0.x] == .shelter
        }
    }
    
    func getPiece(at: Coord) -> Piece? {
        guard self.inBounds(at) else {
            return nil
        }
        return self.lines[at.y][at.x]
    }
    
    func inBounds(_ coord: Coord) -> Bool {
        return coord.y >= 0 && coord.y < self.height && coord.x >= 0 && coord.x < self.width
    }
    
    func allCoords() -> AllCoords {
        return AllCoords(height: self.height, width: self.width)
    }
    
    var distanceCache: [CoordPair: Int] = [:]
    mutating func findMinDistanceFromShelter(from: Coord) -> Int {
        let idx = from.x + self.width * from.y
        return self.distanceFromShelters.compactMap { $0[idx] }.min()!
    }
    func findDistancesFromPoint(from: Coord, to: [Coord]) -> [Int?] {
        var prims: [[Int?]] = Array(repeating: Array(repeating: nil, count: width), count: height)
        
        var partialResult: [Int] = []
        for target in to {
            let pair = CoordPair(from: from, to: target)
            if let result = distanceCache[pair] {
                partialResult.append(result)
            } else {
                break
            }
        }
        if partialResult.count == to.count {
            return partialResult
        }
        
        prims[from.y][from.x] = 0
        var queue: Deque<Coord> = [from]
        while let next = queue.popFirst() {
            let prim = prims[next.y][next.x]!
            let neighbors = next
                .allNeighbors()
                .filter { getPiece(at: $0) != .crystal && prims[$0.y][$0.x] == nil }
            
            for neighbor in neighbors {
                prims[neighbor.y][neighbor.x] = prim + 1
                queue.append(neighbor)
            }
        }
        
        var toDistances: [Int?] = Array(repeating: Int.max, count: to.count)
        for toIdx in 0..<(to.count) {
            let target = to[toIdx]
            toDistances[toIdx] = prims[target.y][target.x]
        }
        
        return toDistances
    }
    
    func printRegion(robots: Set<Coord>) {
        for y in 0..<height {
            var output = ""
            for x in 0..<width {
                let coord = Coord(x, y)
                let piece = getPiece(at: coord)
                if robots.contains(coord) {
                    output += "@"
                } else if piece == .robot {
                    output += "."
                } else if let piece = piece {
                    output += String(piece.rawValue)
                }
            }
            print(output)
        }
    }
}

struct State: Hashable, Comparable {
    static func < (lhs: borrowing State, rhs: borrowing State) -> Bool {
        return lhs.minDistancePossible < rhs.minDistancePossible
    }
    
    let robots: [Coord]
    let moves: Int
    let minDistancePossible: Int
    
    func move(to: Direction, region: inout Region) -> State {
        let newRobots = robots.map { robot in
            let next = robot.getNeighbor(dir: to)
            guard let piece = region.getPiece(at: next) else {
                print("off the wall at \(next)")
                exit(1)
            }
            if piece == .crystal {
                return robot
            } else {
                return next
            }
        }
        let maxMinDistance: Int = newRobots.map { region.findMinDistanceFromShelter(from: $0) }.max()!
        return State(robots: newRobots, moves: moves + 1, minDistancePossible: moves + 1 + maxMinDistance)
    }
}

func findMinDistances(region: Region) -> Int {
    let robots = region.allCoords().filter { region.getPiece(at: $0) == .robot }
    let shelters = region.shelters
    var robotShelterDistances: [[Int?]] = robots.map { region.findDistancesFromPoint(from: $0, to: shelters) }

    var total = 0
    var assignedRobots: Set<Int> = []
    // greedy algorithm
    for _ in 0..<robots.count {
        var shortestDist = Int.max
        var closestRobotIdx = Int.max
        var closestShelterIdx = Int.max
        for robotIdx in 0..<robots.count {
            for shelterIdx in 0..<shelters.count {
                guard let dist = robotShelterDistances[robotIdx][shelterIdx] else {
                    continue
                }
                guard !assignedRobots.contains(robotIdx) else {
                    continue
                }
                if dist < shortestDist {
                    closestRobotIdx = robotIdx
                    closestShelterIdx = shelterIdx
                    shortestDist = dist
                }
            }
        }
        guard shortestDist != Int.max else {
            print("shortest dist is max!!")
            exit(1)
        }
        total += shortestDist
        for robotIdx in 0..<robots.count {
            robotShelterDistances[robotIdx][closestShelterIdx] = nil
        }
        assignedRobots.insert(closestRobotIdx)
    }
    return total
        
}

func partOne() {
    let totalMultipliedDists = regions
        .map { findMinDistances(region: $0) }
        .reduce(1, *)

    print("Total Multiplied Distances: \(totalMultipliedDists)")
}

func findMinSimultaneousMoves(region: inout Region) -> Int {
    let startingRobots = region.allCoords().filter { region.getPiece(at: $0) == .robot }
    let shelters = Set(region.allCoords().filter { region.getPiece(at: $0) == .shelter})

    var seen: Set<Set<Coord>> = []
    //var queue: Deque<State> = [State(robots: startingRobots, moves: 0)]
    var queue: Heap<State> = [State(robots: startingRobots, moves: 0, minDistancePossible: 0)]
    
    var iterations = 0
    var hits = 0
    while let next = queue.popMin() {
        let robotSet = Set(next.robots)
        iterations += 1
        if seen.contains(robotSet) {
            hits += 1
            continue
        }
        //region.printRegion(robots: robotSet)
        seen.insert(robotSet)
        
        // no overlapping
        if robotSet.count != next.robots.count {
            continue
        }
        
        if robotSet == shelters {
            return next.moves
        }
        
        let nextSteps = ALL_DIRECTIONS.map { next.move(to: $0, region: &region) }
        queue.insert(contentsOf: nextSteps)
    }
    print("Could not find arrangement")
    exit(1)
}

func partTwo() {
    var totalMultipliedSeqs = 1
    for regionIdx in 0..<regions.count {
        totalMultipliedSeqs *= findMinSimultaneousMoves(region: &regions[regionIdx])
        
    }

    print("Total Multiplied Instruction Sequences: \(totalMultipliedSeqs)")
}

if PART_TWO {
    partTwo()
} else {
    partOne()
}
