/// Values that flow down the structure while it is being resolved, like SwiftUI's `EnvironmentValues`.
///
/// As in SwiftUI, the modifier closest to the content wins.
public struct GrammarEnvironment: Sendable {

  var tense: Tense = .present
  var polarity: Polarity = .affirmative
  var mood: Mood = .declarative

  var number: GrammaticalNumber = .singular
  var grammaticalCase: GrammaticalCase = .subjective

  /// Person and number of the noun that a gap stands for.
  var antecedent: Agreement = .thirdSingular

  init() {}

  /// The environment for a subject or an object.
  func argument(_ grammaticalCase: GrammaticalCase) -> Self {
    var copy = self
    copy.grammaticalCase = grammaticalCase
    copy.number = .singular
    return copy
  }

  /// The environment for a relative clause.
  ///
  /// Tense keeps flowing. Negation, questions and time adverbs belong to one clause, so they stop here.
  func relativeClause(antecedent: Agreement) -> Self {
    var copy = self
    copy.tense.time = nil
    copy.polarity = .affirmative
    copy.mood = .declarative
    copy.antecedent = antecedent
    return copy
  }
}

enum GrammaticalNumber: Sendable, Hashable { case singular, plural }

enum GrammaticalCase: Sendable, Hashable { case subjective, objective }

struct Agreement: Sendable, Hashable {
  enum Person: Sendable, Hashable { case first, second, third }

  var person: Person
  var number: GrammaticalNumber

  static let thirdSingular = Agreement(person: .third, number: .singular)

  var isThirdSingular: Bool { self == .thirdSingular }
}

enum Polarity: Sendable, Hashable {
  case affirmative
  case negative(NegationStyle)
}

public enum NegationStyle: Sendable, Hashable {
  /// "did not"
  case full
  /// "didn't"
  case contracted
}

enum Mood: Sendable, Hashable {
  case declarative
  case yesNoQuestion
  case question(word: String)
}

/// The tense of a clause, with an optional time adverb that fits it.
///
/// The adverb is part of the tense, so "goes yesterday" can't be written.
public struct Tense: Sendable, Hashable {
  enum Base: Sendable, Hashable { case present, past }

  var base: Base
  var time: String?

  public static let present = Tense(base: .present, time: nil)
  public static let past = Tense(base: .past, time: nil)

  public static func present(_ time: PresentTime) -> Tense { Tense(base: .present, time: time.text) }
  public static func past(_ time: PastTime) -> Tense { Tense(base: .past, time: time.text) }
}

public struct PresentTime: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }

  public static let everyDay = PresentTime("every day")
  public static let today = PresentTime("today")
}

public struct PastTime: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }

  public static let yesterday = PastTime("yesterday")
  public static let lastNight = PastTime("last night")
  public static let lastWeek = PastTime("last week")
  public static let thisMorning = PastTime("this morning")
  public static let today = PastTime("today")
  public static let everyDay = PastTime("every day")
}
