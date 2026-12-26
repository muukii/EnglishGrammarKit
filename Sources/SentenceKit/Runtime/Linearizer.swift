/// Decides the word order, and records which word affects which on the way.
struct Linearizer {

  /// A node under construction.
  ///
  /// A relative pronoun is spoken at the front of its clause but belongs to the verb or the preposition
  /// that lost its argument. So a node can be spoken first and get its parent later.
  private final class Node {
    var role: Role
    var children: [Node] = []
    var tokens: [Int] = []
    /// Where the node belongs among its siblings.
    var position = Int.max
    /// The noun that a relative pronoun stands for.
    var antecedent: Node?

    init(_ role: Role) { self.role = role }
  }

  private struct Piece {
    var text: String
    var node: Node
    var sound: InitialSound = .consonant
    var isIndefiniteArticle = false
    var joinsPrevious = false
  }

  private var pieces: [Piece] = []

  static func render(_ clause: _ResolvedClause) -> Rendering {
    var linearizer = Linearizer()
    let root = Node(.root)
    linearizer.speak(clause, as: root, front: nil)
    return linearizer.finish(root: root, isQuestion: clause.mood != .declarative)
  }

  // MARK: - Words

  private mutating func speak(
    _ text: String,
    as node: Node,
    sound: InitialSound = .consonant,
    joinsPrevious: Bool = false
  ) {
    for (index, part) in text.split(separator: " ").enumerated() {
      node.position = min(node.position, pieces.count)
      node.tokens.append(pieces.count)
      pieces.append(
        Piece(text: String(part), node: node, sound: sound, joinsPrevious: joinsPrevious && index == 0)
      )
    }
  }

  private mutating func speak(
    _ text: String,
    _ role: Role,
    under parent: Node,
    sound: InitialSound = .consonant,
    joinsPrevious: Bool = false
  ) {
    let node = Node(role)
    parent.children.append(node)
    speak(text, as: node, sound: sound, joinsPrevious: joinsPrevious)
  }

  // MARK: - Clauses

  /// - Parameter front: The relative pronoun at the front of the clause. It is handed to whatever has the gap.
  private mutating func speak(_ clause: _ResolvedClause, as verb: Node, front: Node?) {
    var front = front
    if case .question(let word) = clause.mood {
      let node = Node(.object)
      speak(word, as: node)
      front = node
    }

    let isInverted =
      switch clause.mood {
      case .declarative: false
      case .yesNoQuestion: true
      case .question: !clause.subject.isGap  // "Who left?" keeps its order.
      }

    if isInverted {
      speakOperator(of: clause, isInverted: true, as: verb)
      speak(clause.subject, .subject, under: verb, front: front)
    } else {
      speak(clause.subject, .subject, under: verb, front: front)
      speakOperator(of: clause, isInverted: false, as: verb)
    }

    if clause.polarity != .affirmative, !contractsNegation(clause) {
      speak("not", .negation, under: verb)
    }

    for case .frequency(let adverb) in clause.adjuncts { speak(adverb, .frequency, under: verb) }
    for case .mannerBeforeVerb(let adverb) in clause.adjuncts { speak(adverb, .manner, under: verb) }

    if !clause.verb.isBe {
      let needsDo = isInverted || clause.polarity != .affirmative
      speak(needsDo ? clause.verb.base : clause.finiteVerb, as: verb)
    }

    // "picked up the phone", but "picked it up"
    let particleFollowsObject = clause.object?.isPronoun ?? false
    if let particle = clause.verb.particle, !particleFollowsObject { speak(particle, as: verb) }
    if let object = clause.indirectObject { speak(object, .indirectObject, under: verb, front: front) }
    if let object = clause.object { speak(object, .object, under: verb, front: front) }
    if let particle = clause.verb.particle, particleFollowsObject { speak(particle, as: verb) }

    let complementRole: Role = clause.object == nil ? .complement : .objectComplement
    switch clause.complement {
    case nil: break
    case .adjective(let adjective): speak(adjective.word.text, complementRole, under: verb)
    case .phrase(let phrase): speak(phrase, complementRole, under: verb, front: front)
    case .place(let phrase): speak(phrase, .place, under: verb, front: front)
    }
    if let phrase = clause.prepositionalObject {
      speak(phrase, .prepositionalPhrase, under: verb, front: front)
    }

    for case .mannerAfterObject(let adverb) in clause.adjuncts { speak(adverb, .manner, under: verb) }
    for adjunct in clause.adjuncts {
      switch adjunct {
      case .prepositionalPhrase(let phrase): speak(phrase, .prepositionalPhrase, under: verb, front: front)
      case .place(let adverb): speak(adverb, .place, under: verb)
      default: break
      }
    }
    for case .mannerAtEnd(let adverb) in clause.adjuncts { speak(adverb, .manner, under: verb) }
    if let time = clause.tense.time { speak(time, .time, under: verb) }
  }

  /// The word that moves in questions and carries "n't": a form of "be", or "do" where English needs it.
  private mutating func speakOperator(of clause: _ResolvedClause, isInverted: Bool, as verb: Node) {
    if clause.verb.isBe {
      speak(clause.finiteVerb, as: verb)
    } else if isInverted || clause.polarity != .affirmative {
      speak(VerbForms.do.finite(clause.tense.base, clause.subject.agreement), .auxiliary, under: verb)
    }
    if contractsNegation(clause) {
      speak("n't", .negation, under: verb, joinsPrevious: true)
    }
  }

  private func contractsNegation(_ clause: _ResolvedClause) -> Bool {
    // There is no contracted "am not".
    clause.polarity == .negative(.contracted) && clause.finiteVerb != "am"
  }

  // MARK: - Noun phrases

  private mutating func speak(_ phrase: _ResolvedNounPhrase, _ role: Role, under parent: Node, front: Node?) {
    guard case .word(let word) = phrase.head else {
      // The word was already spoken at the front, or isn't spoken at all. Only its place in the tree is left.
      guard let front else { preconditionFailure("A gap outside of a relative clause or a question.") }
      front.role = role
      if front.tokens.isEmpty { front.position = pieces.count }
      parent.children.append(front)
      return
    }

    let head = Node(role)
    parent.children.append(head)

    switch phrase.determiner {
    case nil: break
    case .indefinite:
      speak("a", .determiner, under: head)
      pieces[pieces.count - 1].isIndefiniteArticle = true
    case .word(let word):
      speak(word, .determiner, under: head)
    }

    // `sorted(by:)` isn't documented to be stable, so the written order is part of the key.
    let adjectives = phrase.adjectives.enumerated().sorted {
      ($0.element.category.rawValue, $0.offset) < ($1.element.category.rawValue, $1.offset)
    }
    for (_, adjective) in adjectives {
      speak(adjective.word.text, .adjective, under: head, sound: adjective.word.sound)
    }

    speak(word.text, as: head, sound: word.sound)

    for phrase in phrase.prepositionalPhrases {
      speak(phrase, .prepositionalPhrase, under: head, front: nil)
    }

    for relative in phrase.relativeClauses {
      let verb = Node(.relativeClause)
      head.children.append(verb)
      let pronoun = Node(.object)
      pronoun.antecedent = head
      if let word = relative.pronoun { speak(word, as: pronoun) }
      speak(relative.clause, as: verb, front: pronoun)
    }
  }

  private mutating func speak(
    _ phrase: ResolvedPrepositionalPhrase,
    _ role: Role,
    under parent: Node,
    front: Node?
  ) {
    let preposition = Node(role)
    parent.children.append(preposition)
    speak(phrase.preposition.rawValue, as: preposition)
    speak(phrase.object, .prepositionObject, under: preposition, front: front)
  }

  // MARK: - Finishing

  private mutating func finish(root: Node, isQuestion: Bool) -> Rendering {
    for index in pieces.indices.dropLast() where pieces[index].isIndefiniteArticle {
      pieces[index].text = pieces[index + 1].sound == .vowel ? "an" : "a"
    }
    if let first = pieces.first?.text {
      pieces[0].text = first.prefix(1).uppercased() + first.dropFirst()
    }

    var ids: [ObjectIdentifier: Int] = [:]
    func number(_ node: Node) {
      ids[ObjectIdentifier(node)] = ids.count
      node.children = node.children.enumerated()
        .sorted { ($0.element.position, $0.offset) < ($1.element.position, $1.offset) }
        .map(\.element)
      node.children.forEach(number)
    }
    number(root)

    var text = ""
    var tokens: [Token] = []
    for (index, piece) in pieces.enumerated() {
      if index > 0, !piece.joinsPrevious { text += " " }
      let start = text.count
      text += piece.text
      tokens.append(
        Token(id: index, text: piece.text, range: start..<text.count, nodeID: ids[ObjectIdentifier(piece.node)]!)
      )
    }
    text += isQuestion ? "?" : "."

    return Rendering(text: text, tokens: tokens, tree: freeze(root, ids: ids))
  }

  private func freeze(_ node: Node, ids: [ObjectIdentifier: Int]) -> SyntaxNode {
    SyntaxNode(
      id: ids[ObjectIdentifier(node)]!,
      text: spokenText(of: node),
      tokenIDs: node.tokens,
      role: node.role,
      referentID: node.antecedent.flatMap { ids[ObjectIdentifier($0)] },
      children: node.children.map { freeze($0, ids: ids) }
    )
  }

  private func spokenText(of node: Node) -> String {
    guard let first = node.tokens.first else {
      return node.antecedent.map { "(\(spokenText(of: $0)))" } ?? ""
    }
    var text = pieces[first].text
    for (previous, current) in zip(node.tokens, node.tokens.dropFirst()) {
      text += (current == previous + 1 ? " " : " … ") + pieces[current].text
    }
    return text
  }
}
