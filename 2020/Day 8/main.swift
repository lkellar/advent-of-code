//
//  main.swift
//  Day 8
//
//  Created by Lucas Kellar on 7/27/26.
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
let INSTR_REGEX = /([a-z]{3}) \+?(-?[0-9]+)/

enum InstructionType: String {
    case jump = "jmp"
    case noop = "nop"
    case accume = "acc"
}

struct Instruction {
    let term: InstructionType
    let value: Int?
}

class Console {
    let instructions: [Instruction]
    var accume: Int = 0
    var nextPtr: Int = 0
    var terminated: Bool {
        return self.nextPtr == self.instructions.count
    }
    
    init(instructions: [Instruction]) {
        self.instructions = instructions
    }
    
    func updatePtr(by: Int) {
        self.nextPtr = (self.nextPtr + by)
        if (PART_TWO && self.nextPtr == self.instructions.count) {
            // termination
            return
        }
        self.nextPtr = self.nextPtr % self.instructions.count
    }
    
    func execute() {
        let inst = self.instructions[self.nextPtr]
        switch inst.term {
        case .accume:
            self.accume += inst.value!
            self.updatePtr(by: 1)
        case .noop:
            self.updatePtr(by: 1)
        case .jump:
            self.updatePtr(by: inst.value!)
        }
    }
}

let parsings: [Instruction] = lines.map { line in
    guard let match = line.wholeMatch(of: INSTR_REGEX) else {
        print("CAN'T MATCH LINE")
        exit(1)
    }
    guard let instrType = InstructionType(rawValue: String(match.output.1)) else {
        print("unrecognized instruction")
        exit(1)
    }
    return Instruction(term: instrType, value: Int(match.output.2))
}

func partOne() {
    let console = Console(instructions: parsings)
    var seen = Set<Int>()

    while !seen.contains((console.nextPtr)) {
        seen.insert(console.nextPtr)
        console.execute()
    }

    print("Value before second: \(console.accume)")
}

func partTwo() -> Int {
    var consoles: [Console] = []
    for idx in 0..<parsings.count {
        let instruction = parsings[idx]
        switch instruction.term {
        case .jump:
            let newInstr = Instruction(term: .noop, value: instruction.value)
            consoles.append(Console(instructions: parsings[..<idx] + [newInstr] + parsings[(idx + 1)...]))
        case .noop:
            let newInstr = Instruction(term: .jump, value: instruction.value)
            consoles.append(Console(instructions: parsings[..<idx] + [newInstr] + parsings[(idx + 1)...]))
        default:
            continue
        }
    }
    
    while true {
        for console in consoles {
            console.execute()
            if console.terminated {
                return console.accume
            }
        }
    }
}

if PART_TWO {
    print("Accumulator value at first termination: \(partTwo())")
} else {
    partOne()
}
