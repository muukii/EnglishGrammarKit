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
    /// The noun that a relative pronoun stands for, or the real subject that a formal "it" stands for.
    /// Weak, because the noun already owns the clause that points back at it.
    weak var antecedent: Node?
    /// The word of a node that is left out, when nothing else in the sentence has it: "it" in "as soon as possible".
    var omittedText: String?

    init(_ role: Role) { self.role = role }
  }

  private struct Piece {
    var text: String
    var node: Node
    var sound: InitialSound = .consonant
    var isIndefiniteArticle = false
    var joinsPrevious = false
    var hasComma = false
  }

  private var pieces: [Piece] = []
  /// What a comparison may leave out, because it was said before: "run" and "tall" in "as he can" and "as she is".
  private var said: (verb: Node, graded: Node)?

  static func render(_ parts: _ResolvedParts) -> Rendering {
    var linearizer = Linearizer()
    let root = Node(.root)
    linearizer.speak(parts.first, as: root, front: nil)
    for (conjunction, clause) in parts.others {
      linearizer.pieces[linearizer.pieces.count - 1].hasComma = true
      let verb = Node(.coordinateClause)
      root.children.append(verb)
      linearizer.speak(conjunction, .conjunction, under: verb)
      linearizer.speak(clause, as: verb, front: nil)
    }
    let last = parts.others.last?.clause ?? parts.first
    return linearizer.finish(root: root, isQuestion: last.mood != .declarative)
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
  private mutating func speak(
    _ clause: _ResolvedClause,
    as verb: Node,
    form: VerbGroup.Form = .finite,
    front: Node?
  ) {
    let arguments = clause.arguments
    var front = front
    if clause.isReduced {
      speakReduced(clause, as: verb)
      return
    }
    if case .question(let word) = clause.mood {
      let node = Node(.object)
      speak(word, as: node)
      front = node
    }

    if clause.isEmbedded, clause.mood == .yesNoQuestion { speak("whether", .questionMarker, under: verb) }

    let isInverted =
      switch clause.mood {
      case .declarative: false
      case .yesNoQuestion: !clause.isEmbedded
      case .question: !clause.isEmbedded && !arguments.subject.isGap  // "Who left?" keeps its order.
      }
    let group = VerbGroup(clause, form, isInverted: isInverted)
    let subjectRole: Role = arguments.subject.isFormalSubject ? .formalSubject : .subject

    if !isInverted { speak(arguments.subject, subjectRole, under: verb, front: front) }
    switch group.operator {
    case nil: break
    case .auxiliary(let word): speak(word, .auxiliary, under: verb)
    case .contractedHave(let word): speak(word, .auxiliary, under: verb, joinsPrevious: true)
    case .main(let word): speak(word, as: verb)
    }
    if let negation = group.joinedNegation {
      speak(negation, .negation, under: verb, joinsPrevious: true)
    }
    if isInverted { speak(arguments.subject, subjectRole, under: verb, front: front) }

    if clause.polarity != .affirmative, group.joinedNegation == nil {
      speak("not", .negation, under: verb)
    }
    if form == .toInfinitive, !clause.verb.isOmitted { speak("to", .infinitiveMarker, under: verb) }

    for case .focus(let adverb) in clause.adjuncts { speak(adverb, .focus, under: verb) }
    for case .frequency(let adverb) in clause.adjuncts { speak(adverb, .frequency, under: verb) }
    for case .mannerBeforeVerb(let adverb) in clause.adjuncts { speak(adverb, .manner, under: verb) }

    if let have = group.have { speak(have, .auxiliary, under: verb) }
    if clause.verb.isOmitted {
      verb.position = min(verb.position, pieces.count)
      verb.antecedent = said?.verb
    } else if let main = group.main {
      speak(main, as: verb)
    }

    // "picked up the phone", but "picked it up"
    let particleFollowsObject = arguments.object?.isPronoun ?? false
    if let particle = clause.verb.particle, !particleFollowsObject { speak(particle, as: verb) }
    if let object = arguments.indirectObject { speak(object, .indirectObject, under: verb, front: front) }
    if let object = arguments.object { speak(object, .object, under: verb, front: front) }
    if let particle = clause.verb.particle, particleFollowsObject { speak(particle, as: verb) }

    let complementRole: Role = arguments.object == nil ? .complement : .objectComplement
    switch arguments.complement {
    case nil: break
    case .adjective(let adjective, let degree):
      speak(adjective.word, degree, complementRole, under: verb, verb: verb)
    case .omitted: leaveOutComplement(under: verb)
    case .phrase(let phrase): speak(phrase, complementRole, under: verb, front: front)
    case .bareInfinitive(let clause): speak(clause, complementRole, .bareInfinitive, under: verb)
    }
    if let required = arguments.phrase {
      speak(required.phrase, required.role, under: verb, front: front)
    }

    for case .mannerAfterObject(let adverb) in clause.adjuncts { speak(adverb, .manner, under: verb) }
    for adjunct in clause.adjuncts {
      switch adjunct {
      case .prepositionalPhrase(let phrase): speak(phrase, .prepositionalPhrase, under: verb, front: front)
      case .place(let adverb): speak(adverb, .place, under: verb)
      default: break
      }
    }
    for case .atEnd(let adverb, let role) in clause.adjuncts { speak(adverb, role, under: verb) }
    for adjunct in clause.adjuncts {
      switch adjunct {
      case .time(let adverb): speak(adverb, .time, under: verb)
      case .timePhrase(let phrase): speak(phrase, .time, under: verb, front: nil)
      default: break
      }
    }

    let formalSubject = verb.children.first { $0.role == .formalSubject }
    if let clause = arguments.realSubject {
      formalSubject?.antecedent = speak(clause, .realSubject, .toInfinitive, under: verb)
    }
    for case .purpose(let clause) in clause.adjuncts { speak(clause, .purpose, .toInfinitive, under: verb) }
  }

  /// Speaks a clause without a subject: an infinitive or a gerund.
  ///
  /// - Parameter front: What the gap stands for, in an infinitive that describes a noun.
  @discardableResult
  private mutating func speak(
    _ clause: _ResolvedClause,
    _ role: Role,
    _ form: VerbGroup.Form,
    under parent: Node,
    front: Node? = nil
  ) -> Node {
    let node = Node(role)
    parent.children.append(node)
    speak(clause, as: node, form: form, front: front)
    return node
  }

  /// "possible", where "it is" and the real subject are only in the tree.
  private mutating func speakReduced(_ clause: _ResolvedClause, as verb: Node) {
    let arguments = clause.arguments
    let subject = Node(.formalSubject)
    subject.omittedText = "it"
    subject.position = pieces.count
    verb.omittedText = clause.verb.finite(clause.tense, arguments.subject.agreement)
    verb.position = min(verb.position, pieces.count)
    verb.children.append(subject)
    if case .adjective(let adjective, let degree) = arguments.complement {
      speak(adjective.word, degree, .complement, under: verb, verb: verb)
    }
    if let real = arguments.realSubject {
      subject.antecedent = speak(real, .realSubject, .toInfinitive, under: verb)
    }
  }

  private mutating func leaveOutComplement(under verb: Node) {
    let node = Node(.complement)
    node.position = pieces.count
    node.antecedent = said?.graded
    verb.children.append(node)
  }

  // MARK: - Degrees

  private mutating func speak(_ adverb: ResolvedAdverb, _ role: Role, under verb: Node) {
    speak(Spelling(adverb.text), adverb.degree, role, under: verb, verb: verb)
  }

  /// Speaks an adjective or an adverb with its degree: "as quickly as he can".
  ///
  /// - Parameter verb: What an omitted verb in the comparison stands for.
  private mutating func speak(
    _ word: Spelling, _ degree: _ResolvedDegree?, _ role: Role, under parent: Node, verb: Node
  ) {
    let graded = Node(role)
    parent.children.append(graded)
    guard let degree else {
      speak(word.text, as: graded, sound: word.sound)
      return
    }
    let degreeNode = Node(.degree)
    graded.children.append(degreeNode)
    speak(degree.word.text, as: degreeNode, sound: degree.word.sound)
    speak(word.text, as: graded, sound: word.sound)

    for clause in degree.comparison {
      let comparison = Node(.comparisonClause)
      degreeNode.children.append(comparison)
      speak("as", .comparisonMarker, under: comparison)
      let outer = said
      said = (verb, graded)
      speak(clause, as: comparison, front: nil)
      said = outer
    }
  }

  // MARK: - Noun phrases

  private mutating func speak(_ phrase: _ResolvedNounPhrase, _ role: Role, under parent: Node, front: Node?) {
    let word: Spelling
    switch phrase.head {
    case .word(let head): word = head
    case .unspoken: return
    case .gerund(let clause):
      speak(clause, role, .gerund, under: parent)
      return
    case .bareInfinitive(let clause):
      speak(clause, role, .bareInfinitive, under: parent)
      return
    case .infinitive(let clause):
      speak(clause, role, .toInfinitive, under: parent)
      return
    case .question(let clause):
      let node = Node(role)
      parent.children.append(node)
      speak(clause, as: node, front: nil)
      return
    case .gap:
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
      ($0.element.form.category.rawValue, $0.offset) < ($1.element.form.category.rawValue, $1.offset)
    }
    for (_, adjective) in adjectives {
      speak(adjective.form.word, adjective.degree, .adjective, under: head, verb: parent)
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

    for infinitive in phrase.infinitives {
      let gap = Node(.object)
      gap.antecedent = head
      speak(infinitive, .infinitiveModifier, .toInfinitive, under: head, front: gap)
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
    speak(phrase.preposition, as: preposition)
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
      if piece.hasComma { text += "," }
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
      if let text = node.omittedText { return "(\(text))" }
      return node.antecedent.map { "(\(spokenText(of: $0)))" } ?? ""
    }
    var text = pieces[first].text
    for (previous, current) in zip(node.tokens, node.tokens.dropFirst()) {
      text += (current == previous + 1 ? " " : " … ") + pieces[current].text
    }
    return text
  }
}
