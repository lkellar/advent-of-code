//
//  main.swift
//  Day 4
//
//  Created by Lucas Kellar on 12/4/26.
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

let lines: [[Character]] = contents.split(whereSeparator: \.isNewline).map { Array($0) }

func countFits(candidate: Int, line: [Character]) -> Bool {
    for canIdx in 0..<candidate {
        var char: Character? = nil
        for iteration in stride(from: 0 + canIdx, to: line.count, by: candidate) {
            let next = line[iteration]
            guard next != "?" else {
                continue
            }
            guard let safeChar = char else {
                char = next
                continue
            }
            guard safeChar == next else {
                return false
            }
        }
    }
    return true
}

func findSmallestCount(line: [Character]) -> Int {
    var candidate = 1
    while candidate <= line.count {
        if countFits(candidate: candidate, line: line) {
            return candidate
        }
        candidate += 1
    }
    print("Can't find smallest count somehow for \(line)")
    exit(1)
}

func partOne() -> Int {
    var total = 0
    
    for line in lines {
        let count = findSmallestCount(line: line)
        total += count
    }
    
    return total
}

func partTwo() -> Int {
    let massiveLine = Array(lines.joined())
    return findSmallestCount(line: massiveLine)
}

if PART_TWO {
    print("Smallest instruction for massive barcode: \(partTwo())")
} else {
    print("Sum of smallest instructions: \(partOne())")
}
