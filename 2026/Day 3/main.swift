//
//  main.swift
//  Day 3
//
//  Created by Lucas Kellar on 12/2/26.
//

import Foundation
import OrderedCollections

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

let lines = contents.split(whereSeparator: \.isNewline).map { Array($0).map { space in
    Space(rawValue: space)
}}

let height = lines.count
let width = lines[0].count

enum Space: Character {
    case tree = "#"
    case empty = "."
}

struct Coord: Hashable, AdditiveArithmetic, CustomStringConvertible {
    static func - (lhs: Coord, rhs: Coord) -> Coord {
        return Coord(lhs.x - rhs.x, lhs.y - rhs.y)
    }
    
    static func + (lhs: Coord, rhs: Coord) -> Coord {
        return Coord(lhs.x + rhs.x, lhs.y + rhs.y)
    }
    
    static let zero: Coord = Coord(0, 0)
    
    let x: Int
    let y: Int
    
    init(_ x: Int, _ y: Int) {
        self.x = x
        self.y = y
    }
    
    var description: String {
        return "(\(self.x), \(self.y))"
    }
}

var trees: OrderedSet<Coord> = []

for y in 0..<height {
    for x in 0..<width {
        if lines[y][x] == .tree {
            trees.append(Coord(x,y))
        }
    }
}

var total = 0
var seen: Set<Set<Coord>> = []
for outerIdx in 0..<trees.count {
    let outer = trees[outerIdx]
    for innerIdx in (outerIdx + 1)..<trees.count {
        let inner = trees[innerIdx]
        
        let delta = outer - inner
        let canOne = inner + Coord(-delta.y, delta.x)
        
        // only NON rotated squares
        if !PART_TWO {
            let cornerDelta = outer - canOne
            guard abs(cornerDelta.x) == abs(cornerDelta.y) else {
                continue
            }
        }
        
        let canTwo = canOne + Coord(delta.x, delta.y)
        let canThree = canTwo + Coord(delta.y, -delta.x)
        guard canThree == outer else {
            continue
        }
        let group: Set<Coord> = Set([outer, inner, canOne, canTwo])
        guard !seen.contains(group) else {
            continue
        }
        if trees.contains(canOne) && trees.contains(canTwo) {
            seen.insert(group)
        }
    }
}

if PART_TWO {
    print("Rotable Squares: \(seen.count)")
} else {
    print("NONrotable squares: \(seen.count)")
}
