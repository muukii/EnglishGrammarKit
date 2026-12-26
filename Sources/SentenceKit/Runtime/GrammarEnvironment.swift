/// Values that flow down the structure while it is being resolved, like SwiftUI's `EnvironmentValues`.
///
/// As in SwiftUI, the modifier closest to the content wins.
public struct _GrammarEnvironment: Sendable {

  var tense: Tense = .present
  var polarity: Polarity = .affirmative
  var mood: Mood = .declarative

  var isPlural = false
  var grammaticalCase: GrammaticalCase = .subjective

  /// Person and number of the noun that a gap stands for.
  var antecedent: Agreement = .thirdSingular

  init() {}

  /// The environment for a subject or an object.
  func argument(_ grammaticalCase: GrammaticalCase) -> Self {
    var copy = self
    copy.grammaticalCase = grammaticalCase
    copy.isPlural = false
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

enum GrammaticalCase: Sendable, Hashable { case subjective, objective }

enum Polarity: Sendable, Hashable {
  case affirmative
  case negative(NegationStyle)
}

enum Mood: Sendable, Hashable {
  case declarative
  case yesNoQuestion
  case question(word: String)
}

/// Which verb form a noun phrase takes: "I am", "she is", "they are".
enum Agreement: Sendable, Hashable {
  case firstSingular
  case thirdSingular
  case thirdPlural
  /// "you", and "we": the same forms as the third person plural.
  static let plain = Agreement.thirdPlural
}
