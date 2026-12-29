import Foundation
import SentenceBuilder

// サイトの答えを、手元で見たり、Swiftのコンパイラと突き合わせたりする道具です。
//
//     site-tool catalog               選べるものの一覧
//     site-tool evaluate <query>      1つの文についての答え
//     site-tool answers               突き合わせる文すべての答えを、JSONの1行ずつで
//     site-tool cases <directory>     突き合わせる文を、Swiftのファイルにして書き出す
//     site-tool compare <directory>   コンパイラの出力（*.log）が、サイトの答えと合うかを見る
//
// 使い方は Scripts/check-verdicts.sh にあります。

let arguments = Array(CommandLine.arguments.dropFirst())

func write(_ text: String, to path: String) { try! text.write(toFile: path, atomically: true, encoding: .utf8) }

/// 間違いの文は、ファイルを分けて同時に型検査できるようにします。
let filesOfWrongCases = 8

switch arguments.first {
case "catalog": print(Site.catalog())
case "evaluate": print(Site.evaluate(query: arguments.count > 1 ? arguments[1] : ""))

case "answers":
  for item in Selection.cases() { print(Site.evaluate(query: item.query)) }

case "cases":
  let directory = arguments[1]
  let cases = Selection.cases()
  var correct: [String] = []
  var wrong = [String](repeating: "import EnglishGrammarKit\n", count: filesOfWrongCases)
  var expectations = wrong.map { _ in "" }

  for (index, item) in cases.enumerated() {
    switch item.result {
    case .success(let composed):
      correct.append(
        """
        func case\(index)() {
          let sentence = \(item.code)
          check(#"\(item.query)"#, sentence.render().text, "\(composed.rendering.text)", "\\(type(of: sentence))", "\(composed.type)")
        }

        """)
    case .failure(let rejection):
      let file = index % filesOfWrongCases
      let start = wrong[file].split(separator: "\n", omittingEmptySubsequences: false).count
      // 節として書けても、文にならないもの（She { Be() }）があるので、英文にする所まで書きます。
      wrong[file] += "let case\(index) = \(item.code)\n.render()\n"
      let end = start + item.code.split(separator: "\n").count
      expectations[file] += "\(start)\t\(end)\t\(item.query)\t\(item.hasOtherMistakes ? "" : rejection.message ?? "")\n"
    }
  }
  for file in 0..<filesOfWrongCases {
    write(wrong[file], to: "\(directory)/wrong\(file).swift")
    write(expectations[file], to: "\(directory)/wrong\(file).expected")
  }
  let calls = cases.enumerated().compactMap { if case .success = $1.result { "case\($0)()" } else { nil } }
  for (number, start) in stride(from: 0, to: correct.count, by: 60).enumerated() {
    write(
      "import EnglishGrammarKit\n\n" + correct[start..<min(start + 60, correct.count)].joined(separator: "\n"),
      to: "\(directory)/correct\(number).swift")
  }
  write(
    """
    nonisolated(unsafe) var failures = 0
    func check(_ query: String, _ text: String, _ siteText: String, _ type: String, _ siteType: String) {
      if text == siteText, type == siteType { return }
      failures += 1
      print("✘ \\(query)\\n    コンパイラ: \\(text) \\(type)\\n    サイト:     \\(siteText) \\(siteType)")
    }

    """, to: "\(directory)/check.swift")
  write(
    calls.joined(separator: "\n")
      + "\nprint(\"\\(\(calls.count) - failures) of \(calls.count) sentences are the same\")\nif failures > 0 { fatalError() }\n",
    to: "\(directory)/main.swift")

case "compare":
  let directory = arguments[1]
  var failures = Rejection.missingExplanations.map { "✘ ライブラリに見つからない説明: \($0)" }
  var count = 0
  var explained = 0
  for file in 0..<filesOfWrongCases {
    let log = try! String(contentsOfFile: "\(directory)/wrong\(file).log", encoding: .utf8)
    // "/…/wrong0.swift:12:7: error: …"
    let errors: [(line: Int, message: String)] = log.split(separator: "\n").compactMap { line in
      guard let range = line.range(of: ": error: ") else { return nil }
      let place = line[..<range.lowerBound].split(separator: ":")
      guard place.count >= 2, let number = Int(place[place.count - 2]) else { return nil }
      return (number, String(line[range.upperBound...]))
    }
    let expected = try! String(contentsOfFile: "\(directory)/wrong\(file).expected", encoding: .utf8)
    for line in expected.split(separator: "\n") {
      let fields = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
      let (start, end, query, message) = (Int(fields[0])!, Int(fields[1])!, fields[2], fields[3])
      count += 1
      if !message.isEmpty { explained += 1 }
      let found = errors.filter { (start...end).contains($0.line) }.map(\.message)
      if found.isEmpty {
        failures.append("✘ \(query)\n    サイトは弾いたが、コンパイルできる: \(message)")
      } else if !message.isEmpty, !found.contains(where: { $0.contains(message) }) {
        failures.append("✘ \(query)\n    コンパイラ: \(found.joined(separator: " / "))\n    サイト:     \(message)")
      }
    }
  }
  failures.forEach { print($0) }
  print("\(count - failures.count) of \(count) mistakes are rejected by both, \(explained) with the same explanation expected")
  if !failures.isEmpty || count == 0 { exit(1) }

default:
  print("usage: site-tool catalog | evaluate <query> | answers | cases <directory> | compare <directory>")
  exit(2)
}
