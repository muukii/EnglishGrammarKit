// The output of resolving: every environment value has been applied,
// but nothing has a position in the sentence yet.

public struct _ResolvedNounPhrase: Sendable {
  enum Head: Sendable {
    case word(Word)
    case gap
  }

  var head: Head
  var agreement: Agreement
  /// Pronouns go between a verb and its particle: "picked it up".
  var isPronoun = false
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
  enum Complement: Sendable {
    case adjective(AdjectiveLexeme)
    case phrase(_ResolvedNounPhrase)
    case place(ResolvedPrepositionalPhrase)
  }

  var verb: VerbForms
  var subject: _ResolvedNounPhrase
  var indirectObject: _ResolvedNounPhrase?
  var object: _ResolvedNounPhrase?
  var complement: Complement?
  /// The phrase that the verb asks for: "to music" in "listen to music".
  var prepositionalObject: ResolvedPrepositionalPhrase?
  var adjuncts: [ResolvedAdjunct] = []

  var tense: Tense
  var polarity: Polarity
  var mood: Mood

  /// The verb form that agrees with the subject and the tense.
  var finiteVerb: String { verb.finite(tense.base, subject.agreement) }
}

enum ResolvedAdjunct: Sendable {
  case prepositionalPhrase(ResolvedPrepositionalPhrase)
  case place(String)
  case frequency(String)
  case mannerBeforeVerb(String)
  case mannerAfterObject(String)
  case mannerAtEnd(String)
}

enum PrepositionWord: String, Sendable, Hashable {
  case to, on, `in`, at, from, with, `for`, about
}

/// Lets a public type name a preposition without making the whole list public.
public struct _PrepositionWord: Sendable {
  let value: PrepositionWord
  init(_ value: PrepositionWord) { self.value = value }
}
