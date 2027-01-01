import EnglishGrammarKit

// 選んだ部品を、READMEと同じ入れ子の形のSwiftで書きます。{ } は1行に書かず、入れ子を字下げで見せます。

/// コードの一部。`slot` があれば、画面でそこを押して部品を替えられます。
struct CodePiece: Hashable, Sendable {
  var text: String
  var slot: Slot?
}

struct SourceCode {
  typealias Line = (indent: Int, pieces: [CodePiece])

  let lines: [Line]

  var text: String {
    lines.map { String(repeating: "  ", count: $0.indent) + $0.pieces.map(\.text).joined() }.joined(separator: "\n")
  }

  init(_ selection: Selection) {
    let subject = Self.id(.subject, selection)
    let verb = Self.piece(Self.id(.verb, selection), .verb)
    let parts = Self.parts(selection)
    let predicate = parts.isEmpty ? [(0, [verb, Self.piece("()")])] : Self.block([verb], parts)

    var lines: [Line]
    if let clause = Choices.subjectClauses[subject] {
      lines = Self.lines("All().that(.omitted) { all in\n" + Self.indented(clause) + "\n}", .subject)
      lines += Self.block([Self.piece(".predicate")], predicate)
    } else {
      lines = Self.block([Self.piece(subject, .subject)], predicate)
    }
    self.lines = lines + Self.modifiers(selection)
  }

  // MARK: - 動詞の { } の中

  private static func parts(_ selection: Selection) -> [Line] {
    let adjective: [Line] = [(0, [piece("\(id(.complement, selection))()", .complement)])]
    let him: [Line] = [(0, [piece("He()", .frame)])]
    let whatSheBought = lines(
      "What { thing in\n  She {\n    Buy {\n      thing\n    }\n  }\n}\n.tense(.past)", .frame)
    func preposition(_ word: String) -> [Line] { block([piece(word, .frame)], noun(selection)) }

    return switch selection.frame {
    case .nothing: []
    case .noun: noun(selection)
    case .adjective: adjective
    case .to: preposition("To")
    case .for: preposition("For")
    case .at: preposition("At")
    case .personNoun: him + noun(selection)
    case .personAdjective: him + adjective
    case .nounPlace: noun(selection) + lines("On {\n  The {\n    Table()\n  }\n}", .frame)
    case .nounPerson: noun(selection) + lines("To {\n  He()\n}", .frame)
    case .question: whatSheBought
    case .whether: lines("He {\n  Come()\n}\n.question()\n.modal(.can)", .frame)
    case .personQuestion: him + whatSheBought
    case .personAction: him + lines("Carry {\n  The {\n    Box()\n  }\n}", .frame)
    case .toInfinitive: lines("ToInfinitive {\n  Talk()\n}", .frame)
    case .toGerund: lines("To {\n  Gerund {\n    Talk()\n  }\n}", .frame)
    case .action: lines("Treat {\n  You()\n}\n.to {\n  A {\n    Coffee().serving()\n  }\n}", .frame)
    }
  }

  /// 名詞句。限定詞の `{ }` の中に、名詞と、名詞に付く形容詞や前置詞句を書きます。
  private static func noun(_ selection: Selection) -> [Line] {
    var word = [piece("\(id(.noun, selection))()", .noun)]
    if selection[.number] != 0 { word.append(piece(".plural()", .number)) }
    if selection[.adjective] != 0 {
      let name = id(.adjective, selection)
      // asleep には .asleep() がないので、.adjective に渡します。
      word.append(piece(name == "Asleep" ? ".adjective(.asleep)" : ".\(name.lowercased())()", .adjective))
    }
    var noun: [Line] = [(0, word)]
    let description = Choices.descriptions[selection[.description]].value
    if description == .on { noun += lines(".on {\n  The {\n    Table()\n  }\n}", .description) }
    if selection[.determiner] != 0 { noun = block([piece(id(.determiner, selection), .determiner)], noun) }
    if description == .that || description == .omitted {
      let name = id(.noun, selection).lowercased()
      let label = description == .omitted ? ".that(.omitted)" : ".that"
      let clause = "He {\n  Leave {\n    \(name)\n  }\n}\n.tense(.past)"
      noun += lines("\(label) { \(name) in\n\(indented(clause))\n}", .description)
    }
    return noun
  }

  // MARK: - 文の後ろに付けるドット

  private static func modifiers(_ selection: Selection) -> [Line] {
    var lines: [Line] = []
    func add(_ text: String, _ slot: Slot) { if selection[slot] != 0 { lines.append((0, [piece(text, slot)])) } }

    let adverb = id(.adverb, selection)
    let label =
      switch adverb {
      case "Always": "frequency"
      case "Here", "Home": "place"
      default: "manner"
      }
    add(".\(label)(.\(adverb.lowercased()))", .adverb)
    add(".perfect()", .perfect)
    add(Choices.negatives[selection[.negative]].value == .contracted ? ".negative(.contracted)" : ".negative()", .negative)
    add(".question()", .question)
    add(".tense(\(Slot.tense.choices[selection[.tense]].label))", .tense)
    add(".modal(.\(id(.modal, selection).lowercased()))", .modal)
    return lines
  }

  // MARK: - 行を作る

  private static func id(_ slot: Slot, _ selection: Selection) -> String { slot.choices[selection[slot]].id }

  private static func piece(_ text: String, _ slot: Slot? = nil) -> CodePiece { CodePiece(text: text, slot: slot) }

  /// `head {`、1段下げた `body`、`}`。
  private static func block(_ head: [CodePiece], _ body: [Line]) -> [Line] {
    [(0, head + [piece(" {")])] + body.map { ($0.indent + 1, $0.pieces) } + [(0, [piece("}")])]
  }

  /// 字下げ済みのコードを、同じ `slot` の行にします。
  private static func lines(_ code: String, _ slot: Slot) -> [Line] {
    code.split(separator: "\n").map { line in
      let text = line.drop { $0 == " " }
      return ((line.count - text.count) / 2, [piece(String(text), slot)])
    }
  }

  private static func indented(_ code: String) -> String {
    code.split(separator: "\n").map { "  " + $0 }.joined(separator: "\n")
  }
}
