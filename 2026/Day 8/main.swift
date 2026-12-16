//
//  main.swift
//  Day 8
//
//  Created by Lucas Kellar on 12/8/26.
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

let lines = contents.split(whereSeparator: \.isNewline).map { String($0) }

let seed = String(lines[0].split(separator: " ").last!)
let passwordStart = Int(lines[1].split(separator: " ").last!)!
let passwordLength = Int(lines[2].split(separator: " ").last!)!

// n = (sqrt(8x + 1) - 1) / 2
// some shifting to get it to come out like 1 22 333 444
func findTriangularRoot(T_n: Int) -> Double {
    return ((sqrt(8 * Double(T_n - 1) + 1) - 1) / 2) + 1
}

func getCharacterAt(pos: Int) -> Character {
    guard seed.count < pos else {
        return seed[seed.index(seed.startIndex, offsetBy: pos - 1)]
    }
    let root = Int(findTriangularRoot(T_n: pos - seed.count))
    let start_of_group_index = ((root * (root - 1)) / 2) + seed.count + 1
    let offset = pos - start_of_group_index
    let reversed_offset = root - offset - 1
    
    let new_pos = root + reversed_offset
    
    return getCharacterAt(pos: new_pos)
}
    
let DELTA = PART_TWO ? 100000000000000 : 0

let low = DELTA + passwordStart
var high = low + passwordLength
var output = ""
for pos in low..<high {
    output += String(getCharacterAt(pos: pos))
}
print("Password: \(output)")
