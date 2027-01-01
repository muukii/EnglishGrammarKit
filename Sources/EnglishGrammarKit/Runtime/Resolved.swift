// The output of resolving: every environment value has been applied,
// but nothing has a position in the sentence yet.

public struct _ResolvedNounPhrase: Sendable {
  indirect enum Head: Sendable {
    case word(Spelling)
    case gap
    /// "buying gifts"
    case gerund(_ResolvedClause)
    /// "to buy gifts"
    case infinitive(_ResolvedClause)
    /// "carry the box" in "help carry the box"
    case bareInfinitive(_ResolvedClause)
    /// "what she bought" in "know what she bought"
    case question(_ResolvedClause)
    /// The subject of an infinitive or a gerund. It isn't spoken.
    case unspoken
  }

  var head: Head
  var agreement: Agreement
  /// Personal pronouns go between a verb and its particle: "picked it up".
  var isPronoun = false
  /// The "it" of "it is great to …", which only holds the place of the real subject.
  var isFormalSubject = false
  var determiner: _Determiner?
  var adjectives: [(form: AdjectiveForm, degree: _ResolvedDegree?)] = []
  var prepositionalPhrases: [ResolvedPrepositionalPhrase] = []
  var relativeClauses: [ResolvedRelativeClause] = []
  /// "to read" in "a book to read"
  var infinitives: [_ResolvedClause] = []

  var isGap: Bool {
    if case .gap = head { true } else { false }
  }

  static func gap(in environment: _GrammarEnvironment) -> Self {
    _ResolvedNounPhrase(head: .gap, agreement: environment.antecedent)
  }

  static let unspoken = _ResolvedNounPhrase(head: .unspoken, agreement: .thirdSingular)
  static let formalSubject = _ResolvedNounPhrase(
    head: .word(Spelling("it")), agreement: .thirdSingular, isPronoun: true, isFormalSubject: true)
}

struct ResolvedPrepositionalPhrase: Sendable {
  var preposition: String
  var object: _ResolvedNounPhrase
}

/// A phrase that the verb can't do without, and what it is to the verb.
public struct _ResolvedRequiredPhrase: Sendable {
  var phrase: ResolvedPrepositionalPhrase
  var role: Role
}

struct ResolvedRelativeClause: Sendable {
  /// `nil` when the relative pronoun is left out: "the phone he left".
  var pronoun: String?
  var clause: _ResolvedClause
}

/// What a sentence pattern puts around the verb. The subject joins when the predicate gets one.
public struct _ResolvedArguments: Sendable {
  var subject: _ResolvedNounPhrase
  var indirectObject: _ResolvedNounPhrase?
  var object: _ResolvedNounPhrase?
  var complement: _ResolvedComplement?
  /// The phrase that the verb asks for: "to music" in "listen to music".
  var phrase: _ResolvedRequiredPhrase?
  /// "to watch movies" in "it is great to watch movies"
  var realSubject: _ResolvedClause?

  init(
    subject: _ResolvedNounPhrase = .unspoken,
    indirectObject: _ResolvedNounPhrase? = nil,
    object: _ResolvedNounPhrase? = nil,
    complement: _ResolvedComplement? = nil,
    phrase: _ResolvedRequiredPhrase? = nil,
    realSubject: _ResolvedClause? = nil
  ) {
    self.subject = subject
    self.indirectObject = indirectObject
    self.object = object
    self.complement = complement
    self.phrase = phrase
    self.realSubject = realSubject
  }
}

public indirect enum _ResolvedComplement: Sendable {
  case adjective(AdjectiveForm, _ResolvedDegree?)
  /// "tall" in "as tall as she is"
  case omitted
  case phrase(_ResolvedNounPhrase)
  /// "open the box" in "watch him open the box"
  case bareInfinitive(_ResolvedClause)
}

public struct _ResolvedClause: Sendable {
  /// Clauses contain clauses, so the arguments live behind a reference.
  private indirect enum Storage: Sendable { case arguments(_ResolvedArguments) }

  var verb: VerbForms
  private var storage: Storage
  var arguments: _ResolvedArguments {
    get { switch storage { case .arguments(let arguments): arguments } }
    set { storage = .arguments(newValue) }
  }
  var adjuncts: [ResolvedAdjunct] = []

  var tense: _Tense
  var modal: _ModalForms?
  var perfect: _HaveStyle?
  var polarity: _Polarity
  var mood: _Mood
  /// The subject and "be" aren't spoken: "possible" for "it is possible".
  var isReduced = false
  /// A question inside another clause keeps the word order of a statement.
  var isEmbedded = false

  init(verb: VerbForms, arguments: _ResolvedArguments, in environment: _GrammarEnvironment) {
    self.verb = verb
    storage = .arguments(arguments)
    tense = environment.tense
    modal = environment.modal
    perfect = environment.perfect
    polarity = environment.polarity
    mood = environment.mood
  }
}

/// Clauses side by side, joined by conjunctions.
public struct _ResolvedParts: Sendable {
  var first: _ResolvedClause
  var others: [(conjunction: String, clause: _ResolvedClause)] = []
}

public enum _Determiner: Sendable, Hashable {
  /// "a" or "an", decided by the next word.
  case indefinite
  case word(String)
}

/// "very", or "as" with the clause that it brings: "as he can".
public struct _ResolvedDegree: Sendable {
  var word: Spelling
  /// Empty or one clause. The array breaks the recursion.
  var comparison: [_ResolvedClause]
}

struct ResolvedAdverb: Sendable {
  var text: String
  var degree: _ResolvedDegree?

  init(_ text: String, _ degree: _ResolvedDegree? = nil) {
    self.text = text
    self.degree = degree
  }
}

enum ResolvedAdjunct: Sendable {
  case prepositionalPhrase(ResolvedPrepositionalPhrase)
  case place(String)
  case time(ResolvedAdverb)
  /// "last night"
  case timePhrase(_ResolvedNounPhrase)
  case frequency(String)
  case mannerBeforeVerb(String)
  case mannerAfterObject(ResolvedAdverb)
  case atEnd(ResolvedAdverb, Role)
  case focus(String)
  /// "to see it" in "she came to see it"
  case purpose(_ResolvedClause)
}
