/// Values that flow down the structure while it is being resolved, like SwiftUI's `EnvironmentValues`.
///
/// As in SwiftUI, the modifier closest to the content wins.
public struct _GrammarEnvironment: Sendable {

  var tense = _ResolvedTense(base: .present, time: nil)
  /// A modal takes the place of tense, so the one closest to the verb wins between the two.
  var modal: _ModalForms?
  /// Not `nil` in the perfect: "have bought".
  var perfect: HaveStyle?
  var polarity: Polarity = .affirmative
  var mood: Mood = .declarative

  var isPlural = false
  var grammaticalCase: _GrammaticalCase = .subjective

  /// Person and number of the noun that a gap stands for.
  var antecedent: Agreement = .thirdSingular

  init() {}

  /// The environment for a subject or an object.
  func argument(_ grammaticalCase: _GrammaticalCase) -> Self {
    var copy = self
    copy.grammaticalCase = grammaticalCase
    copy.isPlural = false
    return copy
  }

  /// The environment for a question. What is asked for counts as one: "who is", "what is".
  func question(_ mood: Mood) -> Self {
    var copy = self
    copy.mood = mood
    copy.antecedent = .thirdSingular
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

public enum _GrammaticalCase: Sendable, Hashable { case subjective, objective }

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

public struct _ResolvedTense: Sendable, Hashable {
  enum Base: Sendable, Hashable { case present, past }

  var base: Base
  var time: String?
}

enum HaveStyle: Sendable, Hashable { case full, contracted }

enum NegationStyle: Sendable, Hashable { case full, contracted }

public struct _ModalForms: Sendable, Hashable {
  struct Contracted: Sendable, Hashable { let modal, not: String }

  let text: String
  /// "can" + "'t". `nil` for "may" and "might", which are hardly ever contracted.
  let contractedNegative: Contracted?
  /// "cannot" is one word.
  let joinsNot: Bool

  init(_ text: String, contracted: (String, String)?, joinsNot: Bool = false) {
    self.text = text
    self.contractedNegative = contracted.map { Contracted(modal: $0.0, not: $0.1) }
    self.joinsNot = joinsNot
  }
}
