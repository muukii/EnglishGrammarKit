import EnglishGrammarKit

// 画面に渡すJSON。Foundationを使うとwasmがずっと大きくなるので、必要な分だけ自分で書きます。

indirect enum JSON {
  case string(String)
  case number(Int)
  case bool(Bool)
  case null
  case array([JSON])
  case object([(String, JSON)])

  func write(to output: inout String) {
    switch self {
    case .string(let value): Self.write(value, to: &output)
    case .number(let value): output += String(value)
    case .bool(let value): output += value ? "true" : "false"
    case .null: output += "null"
    case .array(let values):
      output += "["
      for (index, value) in values.enumerated() {
        if index > 0 { output += "," }
        value.write(to: &output)
      }
      output += "]"
    case .object(let members):
      output += "{"
      for (index, member) in members.enumerated() {
        if index > 0 { output += "," }
        Self.write(member.0, to: &output)
        output += ":"
        member.1.write(to: &output)
      }
      output += "}"
    }
  }

  private static func write(_ string: String, to output: inout String) {
    output += "\""
    for scalar in string.unicodeScalars {
      switch scalar {
      case "\"": output += "\\\""
      case "\\": output += "\\\\"
      case "\n": output += "\\n"
      case _ where scalar.value < 0x20: output += "\\u00" + (scalar.value < 0x10 ? "0" : "") + String(scalar.value, radix: 16)
      default: output.unicodeScalars.append(scalar)
      }
    }
    output += "\""
  }

  var text: String {
    var output = ""
    write(to: &output)
    return output
  }
}

/// 画面とのやり取り。どちらも、文字列を受け取ってJSONを返すだけです。
public enum Site {
  /// 選べるものの一覧と、最初に見せる例。
  public static func catalog() -> String {
    JSON.object([
      (
        "slots",
        .array(
          Slot.allCases.map { slot in
            .object([
              ("id", .string(slot.rawValue)), ("title", .string(slot.title)),
              (
                "choices",
                .array(slot.choices.map { .object([("id", .string($0.id)), ("label", .string($0.label)), ("note", .string($0.note))]) })
              ),
            ])
          })
      ),
      ("examples", .array(examples.map { .object([("title", .string($0.title)), ("query", .string($0.query))]) })),
    ]).text
  }

  static let examples: [(title: String, query: String)] = [
    ("関係代名詞の節", "subject=She&verb=PickUp&frame=noun&determiner=The&adjective=Old&description=that he left&adverb=Quickly&tense=Past()"),
    ("SVC", "subject=They&verb=Look&frame=adjective&complement=Happy"),
    ("SVOO", "subject=I&verb=Give&frame=personNoun&determiner=A&noun=Book&adjective=Interesting&tense=Past(Yesterday())"),
    ("SVOC", "subject=It&verb=Make&frame=personAdjective&modal=Can"),
    ("疑問文", "subject=He&verb=Buy&frame=noun&noun=Apple&number=複数&question=question&tense=Past()"),
    ("分裂文", "subject=All he has done&verb=Be&frame=action&tense=Past()"),
    ("間接疑問文", "subject=I&verb=Know&frame=question"),
    ("help him do", "subject=She&verb=Help&frame=personAction&tense=Past()"),
    ("get to do", "subject=We&verb=Get&frame=toInfinitive&tense=Past()"),
    ("get to doing", "subject=We&verb=Get&frame=toGerund&tense=Past()"),
    ("間違い: 限定詞がない", "subject=She&verb=Buy&frame=noun&noun=Phone"),
    ("間違い: 自動詞に目的語", "subject=She&verb=Listen&frame=noun&noun=Music"),
    ("間違い: wonder に物", "subject=I&verb=Wonder&frame=noun&determiner=The&noun=Phone"),
    ("間違い: look forward to do", "subject=She&verb=LookForward&frame=toInfinitive"),
    ("間違い: 主語に do がない", "subject=She&verb=Be&frame=action"),
  ]

  /// 1つの文についての、すべての答え。
  public static func evaluate(query: String) -> String {
    let selection = Selection(query: query)
    let active = selection.activeSlots
    var members: [(String, JSON)] = [
      ("query", .string(selection.query)),
      (
        "code",
        .array(
          SourceCode(selection).lines.map { line in
            .object([
              ("indent", .number(line.indent)),
              (
                "pieces",
                .array(
                  line.pieces.map {
                    .object([("text", .string($0.text)), ("slot", $0.slot.map { .string($0.rawValue) } ?? .null)])
                  })
              ),
            ])
          })
      ),
      (
        "slots",
        .array(
          active.map { slot in
            .object([
              ("id", .string(slot.rawValue)), ("selected", .number(selection[slot])),
              // それぞれの選択肢に替えたら、文法に合うか。
              (
                "fits",
                .array(
                  slot.choices.indices.map { .bool(selection.with(slot, $0).rejection() == nil) })
              ),
            ])
          })
      ),
    ]
    switch selection.compose() {
    case .success(let composed):
      let rendering = composed.rendering
      members += [
        ("text", .string(rendering.text)), ("type", .string(composed.type)),
        (
          "tokens",
          .array(
            rendering.tokens.map {
              .object([
                ("text", .string($0.text)), ("start", .number($0.range.lowerBound)), ("end", .number($0.range.upperBound)),
                ("node", .number($0.nodeID)),
              ])
            })
        ),
        ("tree", tree(rendering.tree, under: nil)),
      ]
    case .failure(let rejection):
      members.append(
        (
          "rejection",
          .object([
            ("message", rejection.message.map(JSON.string) ?? .null), ("type", .string(rejection.type)),
            ("rule", .string(rejection.rule)), ("slot", .string(rejection.slot.rawValue)),
          ])
        ))
    }
    return JSON.object(members).text
  }

  private static func tree(_ node: SyntaxNode, under parent: SyntaxNode?) -> JSON {
    .object([
      ("id", .number(node.id)), ("text", .string(node.text)), ("role", .string(node.role.rawValue)),
      ("note", .string(node.role.influence(on: parent?.text ?? ""))),
      ("spoken", .bool(!node.tokenIDs.isEmpty)),
      ("referent", node.referentID.map(JSON.number) ?? .null),
      ("children", .array(node.children.map { tree($0, under: node) })),
    ])
  }
}
