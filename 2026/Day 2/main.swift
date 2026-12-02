//
//  main.swift
//  Day 2
//
//  Created by Lucas Kellar on 12/1/26.
//

import Foundation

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

var colors: [Color] = Array(contents).compactMap{ Color(rawValue: String($0)) }

enum Color: String {
    case red = "r"
    case orange = "o"
    case yellow = "y"
    case green = "g"
    case blue = "b"
    case violet = "v"
}

let order: [Color: Int] = [.red: 0, .orange: 1, .yellow: 2, .green: 3, .blue: 4, .violet: 5]

func distance(_ from: Color, _ to: Color) -> Int {
    let next = order[to]!
    let curr = order[from]!
    var distance = next - curr
    if distance <= 0 {
        distance += 6
    }
    return distance
}

func partOne() -> Int {
    var total = 0
    var currentColor = Color.red
    for color in colors {
        total += distance(currentColor, color)
        currentColor = color
    }
    return total

}
func partTwo() -> Int {
    var remaining = Set(colors)
    var total = 6
    var current: Color = .red
    guard remaining.contains(.red) else {
        print("Initial pattern did not contain red it appears. Bad assumption!")
        exit(1)
    }
    while !colors.isEmpty {
        let count = colors.count { $0 == current }
        // distance for each subsequent cycle
        total += (order.count * (count - 1))
        colors.removeAll { $0 == current }
        remaining.remove(current)
        if remaining.isEmpty {
            return total
        }
        let farthest: Color = remaining.max { one, two in
            return distance(current, one) < distance(current, two)
        }!
        
        total += distance(current, farthest)
        current = farthest
    }
    print("Should have quit by now")
    exit(1)
}

if PART_TWO {
    print("Longest Possible Sequence: \(partTwo())")
} else {
    print("Initial Distance: \(partOne())")
}
