extension VerbHeaded where Saturation: Independent {
  /// 英文と木を作ります。
  public func render() -> Rendering {
    Linearizer.render(_resolveParts(in: _GrammarEnvironment()))
  }
}

extension VerbHeaded where Saturation == Subjectless {
  @available(*, unavailable, message: "主語がないので、文になりません。She { … } のように主語の中に書くか、動名詞や to 不定詞としてほかの文の中で使います")
  public func render() -> Rendering { fatalError() }
}

/// A finished sentence: its text, its words, and which word affects which.
public struct Rendering: Sendable, Hashable, Codable {
  /// "She picked up the phone."
  public let text: String
  public let tokens: [Token]
  /// The main verb, with everything that depends on it below.
  public let tree: SyntaxNode

  /// The node that a word belongs to. "picked" and "up" share one node.
  public func node(containing token: Token) -> SyntaxNode? {
    tree.first { $0.id == token.nodeID }
  }

  /// The node that `node` affects. `nil` for the main verb.
  public func head(of node: SyntaxNode) -> SyntaxNode? {
    tree.first { $0.children.contains { $0.id == node.id } }
  }

  /// The node that a word affects. `nil` for the main verb.
  public func head(of token: Token) -> SyntaxNode? {
    node(containing: token).flatMap(head(of:))
  }
}

extension Rendering: CustomStringConvertible {
  public var description: String { text }
}

/// One tappable piece of the sentence.
public struct Token: Sendable, Hashable, Codable, Identifiable {
  /// The position in `Rendering.tokens`.
  public let id: Int
  public let text: String
  /// Offsets into `Rendering.text`, counted in characters.
  public let range: Range<Int>
  public let nodeID: SyntaxNode.ID
}

/// A word, and the words that affect it.
public struct SyntaxNode: Sendable, Hashable, Codable, Identifiable {
  public let id: Int
  /// The words of this node only. Words with others between them are joined by "…": "picked … up".
  /// Words that aren't spoken are in parentheses: "(it)" and "(is)" in "as soon as possible".
  public let text: String
  /// Empty when the word isn't spoken, like the left-out relative pronoun in "the phone he left".
  public let tokenIDs: [Token.ID]
  /// How this node affects the node above it.
  public let role: Role
  /// For a relative pronoun: the noun that it stands for. For the "it" of "it is great to …": the real subject.
  public let referentID: SyntaxNode.ID?
  /// In the order of the sentence.
  public let children: [SyntaxNode]

  /// Searches this node and everything below it.
  public func first(where predicate: (SyntaxNode) -> Bool) -> SyntaxNode? {
    if predicate(self) { return self }
    for child in children {
      if let found = child.first(where: predicate) { return found }
    }
    return nil
  }
}

public enum Role: String, Sendable, Hashable, Codable, CaseIterable {
  case root
  case subject
  case formalSubject
  case realSubject
  case indirectObject
  case object
  case complement
  case objectComplement
  case determiner
  case adjective
  case relativeClause
  case infinitiveModifier
  case prepositionalPhrase
  case prepositionObject
  case auxiliary
  case negation
  case infinitiveMarker
  case focus
  case frequency
  case manner
  case place
  case time
  case purpose
  case degree
  case comparisonClause
  case comparisonMarker
  case questionMarker
  case coordinateClause
  case conjunction

  /// A short Japanese note on what a word with this role does to `head`.
  public func influence(on head: String) -> String {
    switch self {
    case .root: "文の中心"
    case .subject: "\(head) の主語"
    case .formalSubject: "\(head) の形式主語（本当の主語の代わり）"
    case .realSubject: "\(head) の本当の主語"
    case .indirectObject: "\(head) の間接目的語（受け手）"
    case .object: "\(head) の目的語"
    case .complement: "\(head) の補語（主語を説明する）"
    case .objectComplement: "\(head) の補語（目的語を説明する）"
    case .determiner: "\(head) を限定する"
    case .adjective: "どんな \(head) か"
    case .relativeClause: "どの \(head) かを説明する節"
    case .infinitiveModifier: "どんな \(head) かを説明する to 不定詞"
    case .prepositionalPhrase: "\(head) にかかる前置詞句"
    case .prepositionObject: "\(head) の目的語"
    case .auxiliary: "\(head) を助けて、時制や可能性、疑問などを表す"
    case .negation: "\(head) を打ち消す"
    case .infinitiveMarker: "\(head) を to 不定詞にする"
    case .focus: "\(head) に「〜も」などの意味を足す"
    case .frequency: "どのくらいの頻度で \(head) か"
    case .manner: "どのように \(head) か"
    case .place: "どこで・どこへ \(head) か"
    case .time: "いつ \(head) か"
    case .purpose: "何のために \(head) か"
    case .degree: "どのくらい \(head) か"
    case .comparisonClause: "\(head) が、何と同じくらいかを言う節"
    case .comparisonMarker: "比べる節をつなぐ"
    case .questionMarker: "\(head) の節が「〜かどうか」という問いだと示す"
    case .coordinateClause: "\(head) の文と対等につながる文"
    case .conjunction: "\(head) の文を前の文につなぐ"
    }
  }
}

extension SyntaxNode {
  /// The tree as text, for logs and previews.
  public var treeDescription: String {
    var lines = ["\(text)  … \(Role.root.influence(on: ""))"]
    appendChildren(to: &lines, indent: "", root: self)
    return lines.joined(separator: "\n")
  }

  private func appendChildren(to lines: inout [String], indent: String, root: SyntaxNode) {
    for (index, child) in children.enumerated() {
      let isLast = index == children.count - 1
      var note = child.role.influence(on: text)
      if let referentID = child.referentID, let referent = root.first(where: { $0.id == referentID }) {
        note += "（＝\(referent.text)）"
      }
      lines.append("\(indent)\(isLast ? "└─ " : "├─ ")\(child.text)  … \(note)")
      child.appendChildren(to: &lines, indent: indent + (isLast ? "   " : "│  "), root: root)
    }
  }
}
