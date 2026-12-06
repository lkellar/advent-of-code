//
//  main.swift
//  Day 6
//
//  Created by Lucas Kellar on 12/6/26.
//

import Foundation
import DequeModule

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

let lines = contents.split(whereSeparator: \.isNewline).map { String($0) }

var graph: [Int: [Int]] = [:]

for line in lines {
    let splits = line.split(separator: "-")
    let source = Int(splits[0])!
    let dests = splits[1]
        .split(separator: ",")
        .map { Int($0)! }
    
    for dest in dests {
        if let existing = graph[dest] {
            graph[dest] = existing + [source]
        } else {
            graph[dest] = [source]
        }
    }
    if let existing = graph[source] {
        graph[source] = existing + dests
    } else {
        graph[source] = dests
    }
}

func partOne() -> Int {
    while graph.count > 1 {
        var next = graph
        let borderKeys = graph.filter { key, val in
            return val.count < 4
        }
        for key in borderKeys.keys {
            for neighbor in graph[key]! {
                if let neighborAdj = next[neighbor] {
                    next[neighbor] = neighborAdj.filter { $0 != key}
                }
            }
            next[key] = nil
        }
        graph = next
    }

    guard let center = graph.keys.first else {
        print("graph count is \(graph.count)")
        exit(1)
    }
    return center
}

struct Coord: Hashable {
    let x: Int
    let y: Int
    
    init(_ x: Int, _ y: Int) {
        self.x = x
        self.y = y
    }
    
    func neighborsAt(dist: Int) -> [Coord] {
        return (-dist...dist).flatMap { deltaX in
            let deltaY = dist - abs(deltaX)
            return [
                Coord(self.x + deltaX, self.y + deltaY),
                Coord(self.x + deltaX, self.y - deltaY)
            ]
        }
    }
}

let PART_TWO_COORDS: [Int: Coord] = [
    1: Coord(47, 30),
    2: Coord(29, 59),
    3: Coord(56, 35)
]

func findMinDist(from: Int) -> [Int: Int] {
    var cache: [Int: Int] = [from: 0]
    
    // next, from
    var queue: Deque<(Int, Int)> = Deque(graph[from]!.map {
        return ($0, from)
    })
    while let next = queue.popFirst() {
        let nextId = next.0
        guard cache[nextId] == nil else {
            continue
        }
        let dist = cache[next.1]! + 1
        cache[nextId] = dist
        queue.append(contentsOf: graph[nextId]!.map {
            return ($0, nextId)
        })
    }
    
    return cache
}

func findMinDistFrom(from: Int, to: Int) -> Int {
    var cache: [Int: Int] = [from: 0]
    
    // next, from
    var queue: Deque<(Int, Int)> = Deque(graph[from]!.map {
        return ($0, from)
    })
    while let next = queue.popFirst() {
        let nextId = next.0
        guard cache[nextId] == nil else {
            continue
        }
        let dist = cache[next.1]! + 1
        if nextId == to {
            return dist
        }
        cache[nextId] = dist
        queue.append(contentsOf: graph[nextId]!.map {
            return ($0, nextId)
        })
    }
    
    print("cannot find route from \(from) to \(to)")
    exit(1)
}

let corners: [Int] = graph
    .filter { $1.count == 2}
    .map { $0.key }

let c1 = corners[0]
let distsFromC1 = findMinDist(from: c1)
let edge_length = distsFromC1.values.max()! / 2

func findAdjacentCorners(_ one: Int, _ two: Int) -> [Int: Coord] {
    let c1_possibilities = getPotentialCoordsFor(one)
    let c2_possibilities = getPotentialCoordsFor(two)

    for c1 in c1_possibilities {
        for c2 in c2_possibilities {
            let dist = abs(c1.x - c2.x) + abs(c1.y - c2.y)
            if dist == edge_length && (c1.x == c2.x || c1.y == c2.y) {
                return [one: c1, two: c2]
            }
        }
    }
    print("cant find adjacent corners")
    exit(1)
}

// given known coordinates and ids, determine potential coords
func getPotentialCoordsFor(_ node: Int, knownCoords: [Int : Coord] = PART_TWO_COORDS) -> Set<Coord> {
    let distsFrom: [Int: Int] = knownCoords.keys.reduce(into: [:]) { result, key in  result[key] = findMinDistFrom(from: key, to: node)
    }
    let potentialNeighbors = distsFrom.map { key, val in
        Set(knownCoords[key]!.neighborsAt(dist: val))
    }
    var intersection = potentialNeighbors[0]
    for neighborSet in potentialNeighbors[1...] {
        intersection = neighborSet.intersection(intersection)
    }
    
    return intersection
}

extension Dictionary {
    mutating func merge(_ dict: [Key: Value]){
        for (k, v) in dict {
            updateValue(v, forKey: k)
        }
    }
}

func partTwo() -> Coord {
    var allKnownCoords = PART_TWO_COORDS

    if distsFromC1[corners[1]] == edge_length {
        allKnownCoords.merge(findAdjacentCorners(c1, corners[1]))
        allKnownCoords.merge(findAdjacentCorners(corners[2], corners[3]))
    } else {
        allKnownCoords.merge(findAdjacentCorners(c1, corners[2]))
        allKnownCoords.merge(findAdjacentCorners(corners[1], corners[3]))
    }
    
    let potential2026Loc = getPotentialCoordsFor(2026, knownCoords: allKnownCoords)
    guard potential2026Loc.count == 1 else {
        print("Several remaining options: \(potential2026Loc)")
        exit(1)
    }
    return potential2026Loc.first!
}

if PART_TWO {
    print("Location of 2026: \(partTwo())")
} else {
    print("Center ID: \(partOne())")
}
