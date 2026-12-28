/// The words around the verb, in the form that the clause needs: "can have bought", "does buy", "buying".
///
/// In a finite clause, one word carries tense and agreement. It comes first, it moves in questions and it
/// takes "not". Here it is called the operator: a modal, "have", "be" or "do".
struct VerbGroup {

  enum Form { case finite, toInfinitive, bareInfinitive, gerund }

  enum Operator {
    case auxiliary(String)
    /// "'ve" in "you've"
    case contractedHave(String)
    /// "be" is its own operator: "is she busy?"
    case main(String)
  }

  var `operator`: Operator?
  /// "have" after a modal, or "having" and "have" where there is no operator.
  var have: String?
  /// `nil` when the operator is the verb itself.
  var main: String?
  /// How "not" is spoken after the operator. `nil` when it is a word of its own.
  var joinedNegation: String?

  init(_ clause: _ResolvedClause, _ form: Form, isInverted: Bool) {
    let verb = clause.verb
    let isNegative = clause.polarity != .affirmative
    let isContracted = clause.polarity == .negative(.contracted)

    guard form == .finite else {
      let first = clause.perfect == nil ? verb : .have
      let word = form == .gerund ? first.ing : first.base
      have = clause.perfect == nil ? nil : word
      main = clause.perfect == nil ? word : verb.pastParticiple
      return
    }

    let base = clause.tense.base
    let agreement = clause.arguments.subject.agreement

    if let modal = clause.modal {
      if isContracted, let contracted = modal.contractedNegative {
        `operator` = .auxiliary(contracted.modal)
        joinedNegation = contracted.not
      } else {
        `operator` = .auxiliary(modal.text)
        if isNegative, modal.joinsNot, !isInverted { joinedNegation = "not" }
      }
      have = clause.perfect == nil ? nil : VerbForms.have.base
      main = clause.perfect == nil ? verb.base : verb.pastParticiple
      return
    }

    if let style = clause.perfect {
      let word = VerbForms.have.finite(base, agreement)
      let isPronoun = clause.arguments.subject.isPronoun && !isInverted
      if style == .contracted, isPronoun, !isContracted {
        // 've, 's, 'd
        `operator` = .contractedHave("'" + (word == "have" ? "ve" : String(word.last!)))
      } else {
        `operator` = .auxiliary(word)
      }
      main = verb.pastParticiple
    } else if verb.isBe {
      `operator` = .main(verb.finite(base, agreement))
    } else if isInverted || isNegative {
      `operator` = .auxiliary(VerbForms.do.finite(base, agreement))
      main = verb.base
    } else {
      main = verb.finite(base, agreement)
    }

    // There is no contracted "am not".
    let isAm = verb.isBe && clause.perfect == nil && verb.finite(base, agreement) == "am"
    if isContracted, !isAm { joinedNegation = "n't" }
  }
}
