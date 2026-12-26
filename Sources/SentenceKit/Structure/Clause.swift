/// A verb, together with its arguments and everything attached to it.
///
/// Arguments go in `init`, because the sentence breaks without them.
/// Everything that can be removed is a modifier.
public protocol Clause<Saturation>: Sendable {
  associatedtype Saturation: SentenceKit.Saturation
  associatedtype Body: Clause where Body.Saturation == Saturation

  var body: Body { get }

  /// Implemented by the building blocks of this library. Types that provide `body` don't need it.
  func _resolve(in environment: GrammarEnvironment) -> ResolvedClause
}

extension Clause {
  public func _resolve(in environment: GrammarEnvironment) -> ResolvedClause {
    body._resolve(in: environment)
  }
}

// MARK: - Verbs

public protocol Verb: Sendable {
  static var lexeme: VerbLexeme { get }
}

/// A verb without an object: "go", "sleep".
public protocol IntransitiveVerb: Verb {}

/// A verb with an object: "pick up", "leave".
public protocol TransitiveVerb: Verb {}

/// A transitive verb whose object can be left unsaid: "she reads".
public protocol OptionalObjectVerb: TransitiveVerb {}

enum Argument: Sendable {
  case nominal(any Nominal)
  case gap

  func resolve(_ grammaticalCase: GrammaticalCase, in environment: GrammarEnvironment) -> ResolvedNominal {
    switch self {
    case .nominal(let nominal): nominal._resolve(in: environment.argument(grammaticalCase))
    case .gap: .gap(in: environment)
    }
  }
}

extension ResolvedClause {
  init(
    verb: VerbLexeme,
    subject: Argument,
    object: Argument? = nil,
    complement: Complement? = nil,
    in environment: GrammarEnvironment
  ) {
    self.verb = verb
    self.subject = subject.resolve(.subjective, in: environment)
    self.object = object?.resolve(.objective, in: environment)
    self.complement = complement
    self.tense = environment.tense
    self.polarity = environment.polarity
    self.mood = environment.mood
  }
}

public struct Intransitive<V: IntransitiveVerb, Saturation: SentenceKit.Saturation>: Clause {
  let subject: Argument

  public var body: Self { self }

  public func _resolve(in environment: GrammarEnvironment) -> ResolvedClause {
    ResolvedClause(verb: V.lexeme, subject: subject, in: environment)
  }
}

extension Intransitive where Saturation == Complete {
  public init(subject: some Nominal<some ArgumentForm, some ReferentKind>) {
    self.init(subject: .nominal(subject))
  }
}

extension Intransitive where Saturation == MissingSubject {
  public init(subject: Gap<some ReferentKind>) {
    self.init(subject: .gap)
  }
}

public struct Transitive<V: TransitiveVerb, Saturation: SentenceKit.Saturation>: Clause {
  let subject: Argument
  let object: Argument?

  public var body: Self { self }

  public func _resolve(in environment: GrammarEnvironment) -> ResolvedClause {
    ResolvedClause(verb: V.lexeme, subject: subject, object: object, in: environment)
  }
}

extension Transitive where Saturation == Complete {
  public init(
    subject: some Nominal<some ArgumentForm, some ReferentKind>,
    object: some Nominal<some ArgumentForm, some ReferentKind>
  ) {
    self.init(subject: .nominal(subject), object: .nominal(object))
  }
}

extension Transitive where Saturation == Complete, V: OptionalObjectVerb {
  public init(subject: some Nominal<some ArgumentForm, some ReferentKind>) {
    self.init(subject: .nominal(subject), object: nil)
  }
}

extension Transitive where Saturation == MissingSubject {
  public init(
    subject: Gap<some ReferentKind>,
    object: some Nominal<some ArgumentForm, some ReferentKind>
  ) {
    self.init(subject: .gap, object: .nominal(object))
  }
}

extension Transitive where Saturation == MissingSubject, V: OptionalObjectVerb {
  public init(subject: Gap<some ReferentKind>) {
    self.init(subject: .gap, object: nil)
  }
}

extension Transitive where Saturation == MissingObject {
  public init(
    subject: some Nominal<some ArgumentForm, some ReferentKind>,
    object: Gap<some ReferentKind>
  ) {
    self.init(subject: .nominal(subject), object: .gap)
  }
}

/// "be" links the subject to a complement: "The phone is old."
public struct Be<Saturation: SentenceKit.Saturation>: Clause {
  enum Complement: Sendable {
    case adjective(Adjective)
    case nominal(any Nominal)
    case place(PrepositionalPhrase)
  }

  let subject: Argument
  let complement: Complement

  public var body: Self { self }

  public func _resolve(in environment: GrammarEnvironment) -> ResolvedClause {
    let resolved: ResolvedClause.Complement =
      switch complement {
      case .adjective(let adjective): .adjective(adjective)
      case .nominal(let nominal): .nominal(nominal._resolve(in: environment.argument(.objective)))
      case .place(let phrase): .place(phrase.resolve(in: environment))
      }
    return ResolvedClause(verb: .be, subject: subject, complement: resolved, in: environment)
  }
}

extension Be where Saturation == Complete {
  public init(subject: some Nominal<some ArgumentForm, some ReferentKind>, complement: Adjective) {
    self.init(subject: .nominal(subject), complement: .adjective(complement))
  }
  public init(
    subject: some Nominal<some ArgumentForm, some ReferentKind>,
    complement: some Nominal<some ArgumentForm, some ReferentKind>
  ) {
    self.init(subject: .nominal(subject), complement: .nominal(complement))
  }
  public init(subject: some Nominal<some ArgumentForm, some ReferentKind>, complement: PrepositionalPhrase) {
    self.init(subject: .nominal(subject), complement: .place(complement))
  }
}

extension Be where Saturation == MissingSubject {
  public init(subject: Gap<some ReferentKind>, complement: Adjective) {
    self.init(subject: .gap, complement: .adjective(complement))
  }
  public init(subject: Gap<some ReferentKind>, complement: some Nominal<some ArgumentForm, some ReferentKind>) {
    self.init(subject: .gap, complement: .nominal(complement))
  }
  public init(subject: Gap<some ReferentKind>, complement: PrepositionalPhrase) {
    self.init(subject: .gap, complement: .place(complement))
  }
}

// MARK: - Questions with a question word

/// "What did she pick up?"
///
/// Uses the same gap as a relative clause.
public struct What<Content: Clause>: Clause where Content.Saturation: Incomplete {
  let content: Content

  public init(_ content: (Gap<Nonhuman>) -> Content) { self.content = content(Gap()) }

  public var body: some Clause<Complete> { WordQuestion(word: "what", content: content) }
}

/// "Who left the phone?"
public struct Who<Content: Clause>: Clause where Content.Saturation: Incomplete {
  let content: Content

  public init(_ content: (Gap<Human>) -> Content) { self.content = content(Gap()) }

  public var body: some Clause<Complete> { WordQuestion(word: "who", content: content) }
}

struct WordQuestion<Content: Clause>: Clause {
  typealias Saturation = Complete

  let word: String
  let content: Content

  var body: Self { self }

  func _resolve(in environment: GrammarEnvironment) -> ResolvedClause {
    var environment = environment
    environment.mood = .question(word: word)
    environment.antecedent = .thirdSingular
    return content._resolve(in: environment)
  }
}
