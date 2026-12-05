//
//  main.swift
//  Day 5
//
//  Created by Lucas Kellar on 12/5/26.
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

let lines = contents.split(whereSeparator: \.isWhitespace).map { String($0) }

enum Instruction {
    case append(Int)
    case multiply(Int)
    case divide(Int)
    case replace(String, String)
    case octal
    case delete
    
    func execute(on: Int) -> Int {
        switch self {
        case .append(let arg):
            return (on * 10) + arg
        case .multiply(let arg):
            return on * arg
        case .divide(let arg):
            return on / arg
        case .replace(let source, let dest):
            return Int(String(on).replacingOccurrences(of: source, with: dest))!
        case .octal:
            return Int(String(on, radix: 8))!
        case .delete:
            return on / 10
        }
    }
}

let instructions: [Instruction] = lines.map { instr in
    switch instr {
    case "[bksp]":
        return .delete
    case "[oct]":
        return .octal
    case let str where instr.contains("->"):
        // better or worse than regex, who knows
        let parts = str
            .trimmingCharacters(in: .punctuationCharacters)
            .split(separator: "->")
            .map { String($0) }
        return .replace(parts[0], parts[1])
    case let str where instr.starts(with: "[*"):
        let arg = str.trimmingCharacters(in: .punctuationCharacters)
        return .multiply(Int(arg)!)
    case let str where instr.starts(with: "[/"):
        let arg = str.trimmingCharacters(in: .punctuationCharacters)
        return .divide(Int(arg)!)
    default:
        let arg = instr.trimmingCharacters(in: .punctuationCharacters)
        guard let num = Int(arg) else {
            print("trouble parsing default expression: \(instr)")
            exit(1)
        }
        return .append(num)
    }
}

var seen: Set<Int> = []
var queue: Deque<Int> = [0]

func partOne() {
    for _ in 0...3 {
        var nextQueue: Deque<Int> = []
        while let next = queue.popFirst() {
            guard !seen.contains(next) else {
                continue
            }
            seen.insert(next)
            for instr in instructions {
                nextQueue.append(instr.execute(on: next))
            }
        }
        queue = nextQueue
    }
}

func partTwo() {
    while let next = queue.popFirst() {
        guard !seen.contains(next) else {
            continue
        }
        guard next < 10000 else {
            continue
        }
        seen.insert(next)
        for instr in instructions {
            queue.append(instr.execute(on: next))
        }
    }
}

if PART_TWO {
    partTwo()
} else {
    partOne()
}
let sum = seen.reduce(0, +)
print("Total Sum: \(sum)")
