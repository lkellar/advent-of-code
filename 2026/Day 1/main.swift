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

let lines = contents.split(whereSeparator: \.isNewline).map { Int($0)! }

var commons: [Int: Int] = [:]

for num in lines {
    if let existing = commons[num] {
        commons[num] = existing + 1
    } else {
        commons[num] = 1
    }
}

let sorted = commons.sorted { one, two in
    return PART_TWO ? one.value < two.value : one.value >= two.value
}

let total = sorted[0...2].reduce(into: 1) { res, next in
    res *= next.key
}

print("Most / Least three common IDs multiplied: \(total)")
