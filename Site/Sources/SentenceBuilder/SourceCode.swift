import EnglishGrammarKit

// 選んだ部品を、READMEと同じ入れ子の形のSwiftで書きます。

/// コードの一部。`slot` があれば、画面でそこを押して部品を替えられます。
struct CodePiece: Hashable, Sendable {
  var text: String
  var slot: Slot?
}

struct SourceCode {
  private(set) var lines: [(indent: Int, pieces: [CodePiece])] = []

  var text: String {
    lines.map { String(repeating: "  ", count: $0.indent) + $0.pieces.map(\.text).joined() }.joined(separator: "\n")
  }

  init(_ selection: Selection) {
    func id(_ slot: Slot) -> String { slot.choices[selection[slot]].id }
    func slotLabel(_ slot: Slot) -> String { slot.choices[selection[slot]].label }
    func isSet(_ slot: Slot) -> Bool { selection[slot] != 0 }
    func piece(_ text: String, _ slot: Slot? = nil) -> CodePiece { CodePiece(text: text, slot: slot) }

    /// `Phone().plural().old()`
    var noun = [piece("\(id(.noun))()", .noun)]
    if isSet(.number) { noun.append(piece(".plural()", .number)) }
    if isSet(.adjective) {
      let name = id(.adjective)
      // asleep には .asleep() がないので、.adjective に渡します。
      noun.append(piece(name == "Asleep" ? ".adjective(.asleep)" : ".\(name.lowercased())()", .adjective))
    }
    let description = Choices.descriptions[selection[.description]].value
    if description == .on { noun.append(piece(".on { The { Table() } }", .description)) }
    if isSet(.determiner) {
      noun = [piece(id(.determiner), .determiner), piece(" { ")] + noun + [piece(" }")]
    }
    let hasClause = description == .that || description == .omitted

    /// 名詞句。節が付くと3行になります。`before` と `after` は、1行目の前と最後の行の後ろに付けます。
    func nounLines(_ indent: Int, before: String = "", after: String = "") -> [(Int, [CodePiece])] {
      let opening = before.isEmpty ? [] : [piece(before, .frame)]
      let closing = after.isEmpty ? [] : [piece(after, .frame)]
      guard hasClause else { return [(indent, opening + noun + closing)] }
      let name = id(.noun).lowercased()
      let label = description == .omitted ? ".that(.omitted)" : ".that"
      return [
        (indent, opening + noun + [piece("\(label) { \(name) in", .description)]),
        (indent + 1, [piece("He { Leave { \(name) } }.tense(.past)", .description)]),
        (indent, [piece("}", .description)] + closing),
      ]
    }

    let adjective = [piece("\(id(.complement))()", .complement)]
    let him = [piece("He()", .frame)]
    let parts: [(Int, [CodePiece])] =
      switch selection.frame {
      case .nothing: []
      case .noun: nounLines(2)
      case .adjective: [(2, adjective)]
      case .to: nounLines(2, before: "To { ", after: " }")
      case .for: nounLines(2, before: "For { ", after: " }")
      case .at: nounLines(2, before: "At { ", after: " }")
      case .personNoun: [(2, him)] + nounLines(2)
      case .personAdjective: [(2, him), (2, adjective)]
      case .nounPlace: nounLines(2) + [(2, [piece("On { The { Table() } }", .frame)])]
      case .nounPerson: nounLines(2) + [(2, [piece("To { He() }", .frame)])]
      case .action: [(2, [piece("Treat { You() }", .frame)]), (3, [piece(".to { A { Coffee().serving() } }", .frame)])]
      }

    if let clause = Choices.subjectClauses[id(.subject)] {
      add(0, [piece("All().that(.omitted) { all in", .subject)])
      for (index, line) in clause.enumerated() { add(index == 0 ? 1 : 2, [piece(line, .subject)]) }
      add(0, [piece("}", .subject)])
      add(0, [piece(".predicate {")])
    } else {
      add(0, [piece(id(.subject), .subject), piece(" {")])
    }
    if parts.isEmpty {
      add(1, [piece(id(.verb), .verb), piece("()")])
    } else {
      add(1, [piece(id(.verb), .verb), piece(" {")])
      for (indent, pieces) in parts { add(indent, pieces) }
      add(1, [piece("}")])
    }
    add(0, [piece("}")])

    if isSet(.adverb) {
      let label =
        switch id(.adverb) {
        case "Always": "frequency"
        case "Here", "Home": "place"
        default: "manner"
        }
      add(0, [piece(".\(label)(.\(id(.adverb).lowercased()))", .adverb)])
    }
    if isSet(.perfect) { add(0, [piece(".perfect()", .perfect)]) }
    switch Choices.negatives[selection[.negative]].value {
    case .none: break
    case .full: add(0, [piece(".negative()", .negative)])
    case .contracted: add(0, [piece(".negative(.contracted)", .negative)])
    }
    if isSet(.question) { add(0, [piece(".question()", .question)]) }
    if isSet(.tense) { add(0, [piece(".tense(\(slotLabel(.tense)))", .tense)]) }
    if isSet(.modal) { add(0, [piece(".modal(.\(id(.modal).lowercased()))", .modal)]) }
  }

  private mutating func add(_ indent: Int, _ pieces: [CodePiece]) { lines.append((indent, pieces)) }
}
