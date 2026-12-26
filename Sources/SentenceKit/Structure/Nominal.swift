/// A noun, together with everything attached to it.
///
/// Like SwiftUI's `View`, a type can describe itself by returning other nominals from `body`.
public protocol Nominal<Form, Referent>: Sendable {
  associatedtype Form: NominalForm
  associatedtype Referent: ReferentKind
  associatedtype Body: Nominal where Body.Form == Form, Body.Referent == Referent

  var body: Body { get }

  /// Implemented by the building blocks of this library. Types that provide `body` don't need it.
  func _resolve(in environment: GrammarEnvironment) -> ResolvedNominal
}

extension Nominal {
  public func _resolve(in environment: GrammarEnvironment) -> ResolvedNominal {
    body._resolve(in: environment)
  }
}

// MARK: - Words

/// A countable noun. Conform to `ThingNoun` or `PersonNoun` to add a word.
public protocol CountNoun: Nominal where Form == NeedsDeterminer, Body == Self {
  var lexeme: NounLexeme { get }
}

/// "phone", "table"
public protocol ThingNoun: CountNoun where Referent == Nonhuman {}

/// "teacher", "friend"
public protocol PersonNoun: CountNoun where Referent == Human {}

extension CountNoun {
  public var body: Self { self }

  public func _resolve(in environment: GrammarEnvironment) -> ResolvedNominal {
    ResolvedNominal(
      head: .word(environment.number == .plural ? lexeme.plural : lexeme.singular),
      agreement: Agreement(person: .third, number: environment.number)
    )
  }
}

/// A noun that drops its determiner after a preposition when it means the activity: "go to school".
public protocol ActivityPlace: ThingNoun {}

/// An uncountable noun: "water", "music".
public protocol MassNoun: Nominal where Form == Uncountable, Referent == Nonhuman, Body == Self {
  var word: Word { get }
}

extension MassNoun {
  public var body: Self { self }

  public func _resolve(in environment: GrammarEnvironment) -> ResolvedNominal {
    ResolvedNominal(head: .word(word), agreement: .thirdSingular)
  }
}

/// A personal pronoun. Its shape depends on where it is used: "she" / "her".
public protocol Pronoun: Nominal where Form == Standalone, Body == Self {
  var lexeme: PronounLexeme { get }
}

extension Pronoun {
  public var body: Self { self }

  public func _resolve(in environment: GrammarEnvironment) -> ResolvedNominal {
    ResolvedNominal(
      head: .word(environment.grammaticalCase == .subjective ? lexeme.subjective : lexeme.objective),
      agreement: lexeme.agreement,
      isPronoun: true
    )
  }
}

/// A person's name.
public struct Name: Nominal {
  public typealias Form = Standalone
  public typealias Referent = Human

  let word: Word

  public init(_ name: String) { self.word = Word(name) }

  public var body: Self { self }

  public func _resolve(in environment: GrammarEnvironment) -> ResolvedNominal {
    ResolvedNominal(head: .word(word), agreement: .thirdSingular)
  }
}

// MARK: - Modifiers

/// Wraps a nominal and changes how it resolves.
struct ModifiedNominal<Content: Nominal, Form: NominalForm>: Nominal {
  typealias Referent = Content.Referent

  let content: Content
  let resolve: @Sendable (Content, GrammarEnvironment) -> ResolvedNominal

  var body: Self { self }

  func _resolve(in environment: GrammarEnvironment) -> ResolvedNominal {
    resolve(content, environment)
  }
}

extension Nominal {
  /// Resolves the content first, then edits the result.
  func attaching<NewForm: NominalForm>(
    _: NewForm.Type,
    _ attach: @escaping @Sendable (inout ResolvedNominal, GrammarEnvironment) -> Void
  ) -> some Nominal<NewForm, Referent> {
    ModifiedNominal<Self, NewForm>(content: self) { content, environment in
      var nominal = content._resolve(in: environment)
      attach(&nominal, environment)
      return nominal
    }
  }
}

// MARK: Number

extension Nominal where Form == NeedsDeterminer {
  /// "phone" → "phones". Everything that depends on the number follows: "these phones are …".
  public func plural() -> some Nominal<BarePlural, Referent> {
    ModifiedNominal<Self, BarePlural>(content: self) { content, environment in
      var environment = environment
      environment.number = .plural
      return content._resolve(in: environment)
    }
  }
}

// MARK: Determiners

extension Nominal where Form == NeedsDeterminer {
  /// "a phone", "an old phone". The choice between a and an is made from the word that follows.
  public func a() -> some Nominal<Determined, Referent> {
    attaching(Determined.self) { nominal, _ in nominal.determiner = .indefinite }
  }
}

extension Nominal where Form: UndeterminedForm {
  public func determiner(_ determiner: Determiner) -> some Nominal<Determined, Referent> {
    attaching(Determined.self) { nominal, _ in nominal.determiner = determiner }
  }

  public func the() -> some Nominal<Determined, Referent> { determiner(.the) }
  /// "this phone", "these phones"
  public func this() -> some Nominal<Determined, Referent> { determiner(.this) }
  public func my() -> some Nominal<Determined, Referent> { determiner(.my) }
  public func your() -> some Nominal<Determined, Referent> { determiner(.your) }
  public func his() -> some Nominal<Determined, Referent> { determiner(.his) }
  public func her() -> some Nominal<Determined, Referent> { determiner(.her) }
  public func its() -> some Nominal<Determined, Referent> { determiner(.its) }
  public func our() -> some Nominal<Determined, Referent> { determiner(.our) }
  public func their() -> some Nominal<Determined, Referent> { determiner(.their) }
}

// MARK: Adjectives

extension Nominal where Form: DescribableForm {
  /// Adjectives are put in the usual English order (opinion, size, age, color), whatever order they are written in.
  public func adjective(_ adjective: Adjective) -> some Nominal<Form, Referent> {
    attaching(Form.self) { nominal, _ in nominal.adjectives.append(adjective) }
  }

  public func good() -> some Nominal<Form, Referent> { adjective(.good) }
  public func beautiful() -> some Nominal<Form, Referent> { adjective(.beautiful) }
  public func interesting() -> some Nominal<Form, Referent> { adjective(.interesting) }
  public func big() -> some Nominal<Form, Referent> { adjective(.big) }
  public func small() -> some Nominal<Form, Referent> { adjective(.small) }
  public func old() -> some Nominal<Form, Referent> { adjective(.old) }
  public func new() -> some Nominal<Form, Referent> { adjective(.new) }
  public func young() -> some Nominal<Form, Referent> { adjective(.young) }
  public func red() -> some Nominal<Form, Referent> { adjective(.red) }
  public func blue() -> some Nominal<Form, Referent> { adjective(.blue) }
  public func black() -> some Nominal<Form, Referent> { adjective(.black) }
}

// MARK: Prepositional phrases

extension Nominal where Form: DescribableForm {
  /// Attaches the phrase to this noun, not to the verb: "the phone on the table".
  public func prepositional(_ phrase: PrepositionalPhrase) -> some Nominal<Form, Referent> {
    attaching(Form.self) { nominal, environment in
      nominal.prepositionalPhrases.append(phrase.resolve(in: environment))
    }
  }

  public func on(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Nominal<Form, Referent> {
    prepositional(.on(object))
  }
  public func `in`(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Nominal<Form, Referent> {
    prepositional(.in(object))
  }
  public func at(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Nominal<Form, Referent> {
    prepositional(.at(object))
  }
  public func from(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Nominal<Form, Referent> {
    prepositional(.from(object))
  }
  public func with(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Nominal<Form, Referent> {
    prepositional(.with(object))
  }
}
