/// Values that flow down the structure while it is being resolved, like SwiftUI's `EnvironmentValues`.
///
/// As in SwiftUI, the modifier closest to the content wins.
public struct _GrammarEnvironment: Sendable {

  var tense: Tense = .present
  /// A modal takes the place of tense, so the one closest to the verb wins between the two.
  var modal: Modal?
  /// Not `nil` in the perfect: "have bought".
  var perfect: HaveStyle?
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
  func relativeClause(antecedent: Agreement) -> Self {
    var copy = innerClause()
    copy.antecedent = antecedent
    return copy
  }

  /// The environment for a clause inside another one: a relative clause, an infinitive or a gerund.
  ///
  /// Tense keeps flowing. Everything else that belongs to one verb stops here.
  func innerClause() -> Self {
    var copy = self
    copy.tense.time = nil
    copy.modal = nil
    copy.perfect = nil
    copy.polarity = .affirmative
    copy.mood = .declarative
    copy.isPlural = false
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
