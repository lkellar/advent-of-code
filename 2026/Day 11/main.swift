//
//  main.swift
//  Day 11
//
//  Created by Lucas Kellar on 12/24/26.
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

let ADD_REGEX = /^acc = acc \+ (-?[0-9]+)/
let SUB_REGEX = /^acc = (-?[0-9]+) - acc/
let LESS_THAN_REGEX = /if acc < (-?[0-9]+)$/
let GREATER_THAN_REGEX = /if acc > (-?[0-9]+)$/

func processInstruction(instr: String, acc: Int) -> Int {
    if let match = instr.firstMatch(of: LESS_THAN_REGEX) {
        if acc >= Int(match.output.1)! {
            return acc
        }
    }
    if let match = instr.firstMatch(of: GREATER_THAN_REGEX) {
        if acc <= Int(match.output.1)! {
            return acc
        }
    }
    
    if let match = instr.firstMatch(of: ADD_REGEX) {
        return acc + Int(match.output.1)!
    } else if let match = instr.firstMatch(of: SUB_REGEX) {
        return Int(match.output.1)! - acc
    } else {
        print("CANNOT MATCH \(instr)")
        exit(1)
    }
}

extension ClosedRange<Int> {
    // if it doesn't overlap then return nil!
    func realClamped(to: ClosedRange<Int>) -> ClosedRange<Int>? {
        guard to.overlaps(self) else {
            return nil
        }
        return self.clamped(to: to)
    }
}

func findPossibleInputs(instr: String, outputs: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
    var inputs = outputs
    
    if let match = instr.firstMatch(of: ADD_REGEX) {
        let param = Int(match.output.1)!
        inputs = outputs.map { ($0.lowerBound - param)...($0.upperBound - param) }
    } else if let match = instr.firstMatch(of: SUB_REGEX) {
        let param = Int(match.output.1)!
        inputs = outputs.map { (param - $0.upperBound)...(param - $0.lowerBound) }
    } else {
        print("CANNOT MATCH \(instr)")
        exit(1)
    }
    
    if let match = instr.firstMatch(of: LESS_THAN_REGEX) {
        let param = Int(match.output.1)!
        return outputs.compactMap { $0.realClamped(to: param...Int.max) } + inputs.compactMap { $0.realClamped(to: Int.min...(param - 1)) }
    }
    if let match = instr.firstMatch(of: GREATER_THAN_REGEX) {
        let param = Int(match.output.1)!
        return outputs.compactMap { $0.realClamped(to: Int.min...param) } + inputs.compactMap { $0.realClamped(to: (param + 1)...Int.max )}
    }
    
    return inputs
}

func merge(lhs: ClosedRange<Int>, rhs: ClosedRange<Int>) -> ClosedRange<Int> {
    return min(lhs.lowerBound, rhs.lowerBound)...max(lhs.upperBound, rhs.upperBound)
}

func adjacent(lhs: ClosedRange<Int>, rhs: ClosedRange<Int>) -> Bool {
    return lhs.overlaps(rhs) || min(lhs.upperBound, rhs.upperBound) == max(lhs.lowerBound, rhs.lowerBound) - 1
}

func condenseRanges(ranges: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
    var ranges = ranges
    var changed = false
    repeat {
        changed = false
        for outerIdx in 0..<ranges.count {
            let outer = ranges[outerIdx]
            for innerIdx in (outerIdx + 1)..<ranges.count {
                let inner = ranges[innerIdx]
                if adjacent(lhs: outer, rhs: inner) {
                    ranges.append(merge(lhs: outer, rhs: inner))
                    ranges.remove(at: innerIdx)
                    ranges.remove(at: outerIdx)
                    changed = true
                    break
                }
            }
            if changed {
                break
            }
        }
    } while changed
    return ranges
}

func partOne() {
    var acc = 2026
    for line in lines {
        acc = processInstruction(instr: line, acc: acc)
    }
    print("Final result: \(acc)")
}

func partTwo() {
    var accs = [2026...2026]
    //var accs = [2026]
    var iteration = 0
    for line in lines.reversed() {
        accs = findPossibleInputs(instr: line, outputs: accs)
        accs = condenseRanges(ranges: accs)
        print(iteration)
        iteration += 1
    }
    let total = accs.reduce(0) { res, next in
        return res + next.count
    }
    print("Possible location ID count: \(total)")
}

if PART_TWO {
    partTwo()
} else {
    partOne()
}
