public struct Determiner: Sendable, Hashable {
  enum Kind: Sendable, Hashable {
    /// "a" or "an", decided by the next word.
    case indefinite
    case fixed(singular: String, plural: String)
  }

  let kind: Kind

  private init(_ word: String, plural: String? = nil) {
    kind = .fixed(singular: word, plural: plural ?? word)
  }

  private init(kind: Kind) { self.kind = kind }

  static let indefinite = Determiner(kind: .indefinite)

  public static let the = Determiner("the")
  public static let this = Determiner("this", plural: "these")
  public static let my = Determiner("my")
  public static let your = Determiner("your")
  public static let his = Determiner("his")
  public static let her = Determiner("her")
  public static let its = Determiner("its")
  public static let our = Determiner("our")
  public static let their = Determiner("their")
}

public struct Adjective: Sendable, Hashable {
  /// The usual order of English adjectives.
  public enum Category: Int, Sendable, Hashable { case opinion, size, age, color }

  let word: Word
  let category: Category

  public init(_ text: String, _ category: Category, sound: InitialSound? = nil) {
    self.word = Word(text, sound: sound)
    self.category = category
  }

  public static let good = Adjective("good", .opinion)
  public static let beautiful = Adjective("beautiful", .opinion)
  public static let interesting = Adjective("interesting", .opinion)
  public static let happy = Adjective("happy", .opinion)
  public static let busy = Adjective("busy", .opinion)
  public static let tired = Adjective("tired", .opinion)
  public static let big = Adjective("big", .size)
  public static let small = Adjective("small", .size)
  public static let old = Adjective("old", .age)
  public static let new = Adjective("new", .age)
  public static let young = Adjective("young", .age)
  public static let red = Adjective("red", .color)
  public static let blue = Adjective("blue", .color)
  public static let black = Adjective("black", .color)
}

/// An adverb that works both before the verb and at the end.
public struct MannerAdverb: Sendable, Hashable {
  public enum Position: Sendable, Hashable { case beforeVerb, end }

  let text: String
  public init(_ text: String) { self.text = text }

  public static let quickly = MannerAdverb("quickly")
  public static let slowly = MannerAdverb("slowly")
  public static let quietly = MannerAdverb("quietly")
  public static let carefully = MannerAdverb("carefully")
}

/// An adverb that only works after the verb and its object.
public struct FinalMannerAdverb: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }

  public static let well = FinalMannerAdverb("well")
  public static let hard = FinalMannerAdverb("hard")
}

public struct FrequencyAdverb: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }

  public static let always = FrequencyAdverb("always")
  public static let usually = FrequencyAdverb("usually")
  public static let often = FrequencyAdverb("often")
}

public struct PlaceAdverb: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }

  public static let home = PlaceAdverb("home")
  public static let here = PlaceAdverb("here")
  public static let there = PlaceAdverb("there")
}

enum Preposition: String, Sendable, Hashable {
  case to, on, `in`, at, from, with, `for`
}

/// A preposition and its object: "on the table".
public struct PrepositionalPhrase: Sendable {
  let preposition: Preposition
  let object: any Nominal

  func resolve(in environment: GrammarEnvironment) -> ResolvedPrepositionalPhrase {
    ResolvedPrepositionalPhrase(
      preposition: preposition,
      object: object._resolve(in: environment.argument(.objective))
    )
  }

  public static func to(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> Self {
    Self(preposition: .to, object: object)
  }
  public static func on(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> Self {
    Self(preposition: .on, object: object)
  }
  public static func `in`(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> Self {
    Self(preposition: .in, object: object)
  }
  public static func at(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> Self {
    Self(preposition: .at, object: object)
  }
  public static func from(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> Self {
    Self(preposition: .from, object: object)
  }
  public static func with(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> Self {
    Self(preposition: .with, object: object)
  }
  public static func `for`(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> Self {
    Self(preposition: .for, object: object)
  }

  public static func to(_ place: some ActivityPlace) -> Self { Self(preposition: .to, object: place) }
  public static func at(_ place: some ActivityPlace) -> Self { Self(preposition: .at, object: place) }
  public static func from(_ place: some ActivityPlace) -> Self { Self(preposition: .from, object: place) }
}
