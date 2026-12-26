// The output of resolving: every environment value has been applied,
// but nothing has a position in the sentence yet.

public struct ResolvedNominal: Sendable {
  enum Head: Sendable {
    case word(Word)
    case gap
  }

  var head: Head
  var agreement: Agreement
  /// Pronouns go between a verb and its particle: "picked it up".
  var isPronoun = false
  var determiner: Determiner?
  var adjectives: [Adjective] = []
  var prepositionalPhrases: [ResolvedPrepositionalPhrase] = []
  var relativeClauses: [ResolvedRelativeClause] = []

  var isGap: Bool {
    if case .gap = head { true } else { false }
  }

  static func gap(in environment: GrammarEnvironment) -> Self {
    ResolvedNominal(head: .gap, agreement: environment.antecedent)
  }
}

struct ResolvedPrepositionalPhrase: Sendable {
  var preposition: Preposition
  var object: ResolvedNominal
}

struct ResolvedRelativeClause: Sendable {
  /// `nil` when the relative pronoun is left out: "the phone he left".
  var pronoun: String?
  var clause: ResolvedClause
}

public struct ResolvedClause: Sendable {
  enum Complement: Sendable {
    case adjective(Adjective)
    case nominal(ResolvedNominal)
    case place(ResolvedPrepositionalPhrase)
  }

  var verb: VerbLexeme
  var subject: ResolvedNominal
  var object: ResolvedNominal?
  var complement: Complement?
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
