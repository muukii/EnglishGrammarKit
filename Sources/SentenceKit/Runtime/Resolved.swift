// The output of resolving: every environment value has been applied,
// but nothing has a position in the sentence yet.

public struct _ResolvedNounPhrase: Sendable {
  indirect enum Head: Sendable {
    case word(Word)
    case gap
    /// "buying gifts"
    case gerund(_ResolvedClause)
    /// The subject of an infinitive or a gerund. It isn't spoken.
    case unspoken
  }

  var head: Head
  var agreement: Agreement
  /// Personal pronouns go between a verb and its particle: "picked it up".
  var isPronoun = false
  /// The "it" of "it is great to …", which only holds the place of the real subject.
  var isFormalSubject = false
  var determiner: Determiner?
  var adjectives: [AdjectiveLexeme] = []
  var prepositionalPhrases: [ResolvedPrepositionalPhrase] = []
  var relativeClauses: [ResolvedRelativeClause] = []

  var isGap: Bool {
    if case .gap = head { true } else { false }
  }

  static func gap(in environment: _GrammarEnvironment) -> Self {
    _ResolvedNounPhrase(head: .gap, agreement: environment.antecedent)
  }

  static let unspoken = _ResolvedNounPhrase(head: .unspoken, agreement: .thirdSingular)
  static let formalSubject = _ResolvedNounPhrase(
    head: .word(Word("it")), agreement: .thirdSingular, isPronoun: true, isFormalSubject: true)
}

struct ResolvedPrepositionalPhrase: Sendable {
  var preposition: PrepositionWord
  var object: _ResolvedNounPhrase
}

extension ResolvedPrepositionalPhrase {
  init(_ preposition: PrepositionWord, _ object: any NounPhrase, in environment: _GrammarEnvironment) {
    self.init(preposition: preposition, object: object._resolve(in: environment.argument(.objective)))
  }
}

struct ResolvedRelativeClause: Sendable {
  /// `nil` when the relative pronoun is left out: "the phone he left".
  var pronoun: String?
  var clause: _ResolvedClause
}

public struct _ResolvedClause: Sendable {
  /// A clause inside another one of the same type has to live behind a reference.
  indirect enum Inner: Sendable { case clause(_ResolvedClause) }

  indirect enum Complement: Sendable {
    case adjective(AdjectiveLexeme)
    case phrase(_ResolvedNounPhrase)
    case place(ResolvedPrepositionalPhrase)
    /// "open the box" in "watch him open the box"
    case bareInfinitive(_ResolvedClause)
  }

  var verb: VerbForms
  var subject: _ResolvedNounPhrase
  var indirectObject: _ResolvedNounPhrase?
  var object: _ResolvedNounPhrase?
  var complement: Complement?
  /// The phrase that the verb asks for: "to music" in "listen to music".
  var prepositionalObject: ResolvedPrepositionalPhrase?
  /// "to see it" in "it is great to see it"
  var realSubject: _ResolvedClause? { _realSubject.map { switch $0 { case .clause(let clause): clause } } }
  var _realSubject: Inner?
  var adjuncts: [ResolvedAdjunct] = []

  var tense: Tense
  var modal: Modal?
  var perfect: HaveStyle?
  var polarity: Polarity
  var mood: Mood
}

enum ResolvedAdjunct: Sendable {
  case prepositionalPhrase(ResolvedPrepositionalPhrase)
  case place(String)
  case frequency(String)
  case mannerBeforeVerb(String)
  case mannerAfterObject(String)
  case mannerAtEnd(String)
  case focus(String)
  /// "to see it" in "she came to see it"
  case purpose(_ResolvedClause)
}

enum PrepositionWord: String, Sendable, Hashable {
  case to, on, `in`, at, from, with, `for`, about
}

/// Lets a public type name a preposition without making the whole list public.
public struct _PrepositionWord: Sendable {
  let value: PrepositionWord
  init(_ value: PrepositionWord) { self.value = value }
}
