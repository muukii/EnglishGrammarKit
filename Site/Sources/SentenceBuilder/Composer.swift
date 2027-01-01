import EnglishGrammarKit

// 選んだ部品から、ライブラリの型で文を組み立てます。順番は、画面に出すSwiftのコードと同じです。

/// 組み立てられた文。
public struct Composed: Sendable {
  public let rendering: Rendering
  /// `SubjectPredicate<Past<NoTime>, She, …>`
  public let type: String
}

struct Composer {
  let selection: Selection

  private func value<Value>(_ slot: Slot, _ choices: [Choice<Value>]) -> Value { choices[selection[slot]].value }

  func compose() throws(Rejection) -> any Sentence {
    let subject = value(.subject, Choices.subjects)
    let clause = try join(subject, try predicate())
    return try finish(try addAdverb(to: clause))
  }

  // MARK: - 名詞

  private func noun() throws(Rejection) -> any NounHeaded {
    var noun = value(.noun, Choices.nouns)
    if value(.number, Choices.numbers) { noun = try pluralize(noun) }
    if let adjective = value(.adjective, Choices.adjectives) { noun = try describe(noun, with: adjective) }
    let description = value(.description, Choices.descriptions)
    if description == .on { noun = try addPlace(to: noun) }
    if let determiner = value(.determiner, Choices.determiners) { noun = try determine(noun, by: determiner) }
    if description == .that || description == .omitted {
      noun = try addClause(to: noun, omitted: description == .omitted)
    }
    return noun
  }

  private func pluralize<N: NounHeaded>(_ noun: N) throws(Rejection) -> any NounHeaded {
    try require(N.Form.self, "PluralizableForm", Noun_<N>.self as? any TakesPlural.Type, at: .number).apply(noun)
  }

  private func describe<N: NounHeaded>(_ noun: N, with adjective: any Adjective) throws(Rejection) -> any NounHeaded {
    let adjective = try require(
      Swift.type(of: adjective), "AttributiveAdjective", adjective as? any AttributiveAdjective, at: .adjective)
    return try require(N.Form.self, "TakesAdjective", Noun_<N>.self as? any TakesAnyAdjective.Type, at: .adjective)
      .apply(noun, adjective)
  }

  private func addPlace<N: NounHeaded>(to noun: N) throws(Rejection) -> any NounHeaded {
    try require(N.Form.self, "TakesPrepositionalPhrase", Noun_<N>.self as? any TakesOn.Type, at: .description).apply(noun)
  }

  private func determine<N: NounHeaded>(_ noun: N, by determiner: any Determiner) throws(Rejection) -> any NounHeaded {
    let slot = Slot.determiner
    let form = N.Form.self
    switch determiner {
    case let determiner as any _GeneralDeterminer:
      return try require(form, "UndeterminedForm", Noun_<N>.self as? any TakesGeneralDeterminer.Type, at: slot)
        .apply(noun, determiner)
    case let determiner as any _SingularDeterminer:
      return try require(form, "SingularCountForm", Noun_<N>.self as? any TakesSingularDeterminer.Type, at: slot)
        .apply(noun, determiner)
    case is Many:
      return try require(form, "PluralCountForm", Noun_<N>.self as? any TakesMany.Type, at: slot).apply(noun)
    case is Much:
      return try require(form, "MassForm", Noun_<N>.self as? any TakesMuch.Type, at: slot).apply(noun)
    case is This:
      _ = try require(form, "UndeterminedForm", form as? any UndeterminedForm.Type, at: slot)
      return try require(N.Number.self, "TakesThis", Noun_<N>.self as? any TakesThisWord.Type, at: slot).apply(noun)
    default:
      _ = try require(form, "UndeterminedForm", form as? any UndeterminedForm.Type, at: slot)
      return try require(N.Number.self, "TakesThese", Noun_<N>.self as? any TakesTheseWord.Type, at: slot).apply(noun)
    }
  }

  private func addClause<N: NounHeaded>(to noun: N, omitted: Bool) throws(Rejection) -> any NounHeaded {
    _ = try require(N.self, "NounPhrase", noun as? any NounPhrase, at: .determiner, otherwise: Explanation.bareSingular)
    return try require(
      N.Form.self, "DescribableForm", Noun_<N>.self as? any TakesRelativeClause.Type, at: .description
    ).apply(noun, omitted: omitted)
  }

  /// 文に入れられるのは、名詞ではなく名詞句。
  private func nounPhrase() throws(Rejection) -> any NounPhrase {
    let noun = try noun()
    return try require(
      Swift.type(of: noun as Any), "NounPhrase", noun as? any NounPhrase, at: .determiner,
      otherwise: Explanation.bareSingular)
  }

  // MARK: - 動詞

  private func predicate() throws(Rejection) -> any ReadyPredicate {
    let verb = value(.verb, Choices.verbs)
    let type = Swift.type(of: verb as Any)
    let complement = value(.complement, Choices.complements)

    switch selection.frame {
    case .nothing:
      // She { Be() } は、補語を省いた節にはなりますが、文にはなりません。
      if verb is BeVerb {
        let state = Self.stateWithSubject(of: Be())
        _ = try require(state, "Independent", state as? any Independent.Type, at: .frame, otherwise: Explanation.elliptical)
      }
      let verb = try require(
        type, "IntransitiveVerb", verb as? any IntransitiveVerb, at: .frame, otherwise: Explanation.noParts)
      return Self.alone(verb)

    case .noun:
      let object = try nounPhrase()
      // be a teacher の名詞は補語、like music の名詞は目的語。どちらを取るかは動詞が決めます。
      if let verb = verb as? any NominalLinkingVerb, libraryMessages["\(type): NominalLinkingVerb"] == nil {
        return Self.link(verb, object)
      }
      let rule = libraryMessages["\(type): NominalLinkingVerb"] == nil ? "TransitiveVerb" : "NominalLinkingVerb"
      let verb = try require(type, rule, verb as? any TransitiveVerb, at: .frame, otherwise: Explanation.part)
      return Self.act(verb, on: object)

    case .adjective:
      let verb = try require(type, "LinkingVerb", verb as? any LinkingVerb, at: .frame, otherwise: Explanation.part)
      return Self.link(verb, complement)

    case .to:
      let object = try nounPhrase()
      let verb = try require(type, "TakesObjectWithTo", verb as? any TakesObjectWithTo, at: .frame, otherwise: Explanation.part)
      return Self.to(verb, object)
    case .for:
      let object = try nounPhrase()
      let verb = try require(type, "TakesObjectWithFor", verb as? any TakesObjectWithFor, at: .frame, otherwise: Explanation.part)
      return Self.for(verb, object)
    case .at:
      let object = try nounPhrase()
      if verb is BeVerb { return Self.beAt(object) }
      let verb = try require(type, "TakesObjectWithAt", verb as? any TakesObjectWithAt, at: .frame, otherwise: Explanation.part)
      return Self.at(verb, object)

    case .personNoun:
      let object = try nounPhrase()
      let verb = try require(type, "DitransitiveVerb", verb as? any DitransitiveVerb, at: .frame, otherwise: Explanation.twoNouns)
      return try Self.give(verb, object)

    case .personAdjective:
      let verb = try require(
        type, "ComplexTransitiveVerb", verb as? any ComplexTransitiveVerb, at: .frame, otherwise: Explanation.nounAndAdjective)
      return Self.make(verb, complement)

    case .nounPlace:
      let object = try nounPhrase()
      let verb = try require(type, "PlacementVerb", verb as? any PlacementVerb, at: .frame, otherwise: Explanation.twoParts)
      return Self.put(verb, object)

    case .nounPerson:
      let object = try nounPhrase()
      let verb = try require(type, "GiveTypeVerb", verb as? any GiveTypeVerb, at: .frame, otherwise: Explanation.twoParts)
      return Self.giveTo(verb, object)

    case .question:
      let verb = try require(type, "TakesQuestion", verb as? any TakesQuestion, at: .frame, otherwise: Explanation.question)
      return Self.knowWhat(verb)

    case .whether:
      let verb = try require(type, "TakesQuestion", verb as? any TakesQuestion, at: .frame, otherwise: Explanation.question)
      return Self.knowWhether(verb)

    case .personQuestion:
      guard let verb = verb as? any TakesQuestion & DitransitiveVerb else {
        throw Rejection(message: Explanation.twoParts, type: "\(type)", rule: "TakesQuestion", slot: .frame)
      }
      return Self.askWhat(verb)

    case .action:
      if verb is BeVerb { return Be { Treat { You() }.to { A { Coffee().serving() } } } }
      let verb = try require(
        type, "TakesBareInfinitiveObject", verb as? any TakesBareInfinitiveObject, at: .frame, otherwise: Explanation.bareInfinitive)
      return Self.helpTreat(verb)

    case .personAction:
      let verb = try require(
        type, "TakesBareInfinitive", verb as? any TakesBareInfinitive, at: .frame, otherwise: Explanation.nounAndVerb)
      return Self.helpHimCarry(verb)

    case .toInfinitive:
      if verb is BeVerb { return Be { ToInfinitive { Talk() } } }
      let verb = try require(
        type, "TakesToInfinitive", verb as? any TakesToInfinitive, at: .frame, otherwise: Explanation.toInfinitive)
      return Self.getToTalk(verb)

    case .toGerund:
      let verb = try require(type, "TakesObjectWithTo", verb as? any TakesObjectWithTo, at: .frame, otherwise: Explanation.part)
      return Self.getToTalking(verb)
    }
  }

  /// 主語を付けたときの、節の状態。
  private static func stateWithSubject<P: VerbPhrase>(of _: P) -> Any.Type { P.Saturation.WithSubject.self }

  private static func alone(_ verb: some IntransitiveVerb) -> any ReadyPredicate { verb() }
  private static func link(_ verb: some NominalLinkingVerb, _ noun: some NounPhrase) -> any ReadyPredicate { verb { noun } }
  private static func link(_ verb: some LinkingVerb, _ adjective: some Adjective) -> any ReadyPredicate { verb { adjective } }
  private static func act(_ verb: some TransitiveVerb, on object: some NounPhrase) -> any ReadyPredicate { verb { object } }
  private static func to(_ verb: some TakesObjectWithTo, _ object: some NounPhrase) -> any ReadyPredicate { verb { To { object } } }
  private static func `for`(_ verb: some TakesObjectWithFor, _ object: some NounPhrase) -> any ReadyPredicate { verb { For { object } } }
  private static func at(_ verb: some TakesObjectWithAt, _ object: some NounPhrase) -> any ReadyPredicate { verb { At { object } } }
  private static func knowWhat(_ verb: some TakesQuestion) -> any ReadyPredicate {
    verb { What { thing in She { Buy { thing } } }.tense(.past) }
  }
  private static func knowWhether(_ verb: some TakesQuestion) -> any ReadyPredicate {
    verb { He { Come() }.question().modal(.can) }
  }
  private static func askWhat(_ verb: some TakesQuestion & DitransitiveVerb) -> any ReadyPredicate {
    verb {
      He()
      What { thing in She { Buy { thing } } }.tense(.past)
    }
  }
  private static func helpTreat(_ verb: some TakesBareInfinitiveObject) -> any ReadyPredicate {
    verb { Treat { You() }.to { A { Coffee().serving() } } }
  }
  private static func helpHimCarry(_ verb: some TakesBareInfinitive) -> any ReadyPredicate {
    verb {
      He()
      Carry { The { Box() } }
    }
  }
  private static func getToTalk(_ verb: some TakesToInfinitive) -> any ReadyPredicate { verb { ToInfinitive { Talk() } } }
  private static func getToTalking(_ verb: some TakesObjectWithTo) -> any ReadyPredicate { verb { To { Gerund { Talk() } } } }
  private static func beAt(_ object: some NounPhrase) -> any ReadyPredicate { Be { At { object } } }

  private static func give<V: DitransitiveVerb, O: NounPhrase>(_ verb: V, _ object: O) throws(Rejection) -> any ReadyPredicate {
    _ = try require(
      V._TakesNounComplement.self, "_No", V._TakesNounComplement.self as? _No.Type, at: .frame,
      otherwise: Explanation.ambiguousNouns)
    return try require(
      O.Form.self, "DirectObjectForm", TwoObjects<V, O>.self as? any TakesPersonAndNoun.Type, at: .noun
    ).apply(verb, object)
  }

  private static func make(_ verb: some ComplexTransitiveVerb, _ adjective: some Adjective) -> any ReadyPredicate {
    verb {
      He()
      adjective
    }
  }

  private static func put(_ verb: some PlacementVerb, _ object: some NounPhrase) -> any ReadyPredicate {
    verb {
      object
      On { The { Table() } }
    }
  }

  private static func giveTo(_ verb: some GiveTypeVerb, _ object: some NounPhrase) -> any ReadyPredicate {
    verb {
      object
      To { He() }
    }
  }

  // MARK: - 主語と述語

  private func join<S: NounPhrase, P: ReadyPredicate>(_ subject: S, _ predicate: P) throws(Rejection) -> any PlainClause {
    let demand = P._SubjectDemand.self
    let trial = Joining<S, P>.self
    // be の後ろの原形を取れるのは、do のある主語だけ。ほかの主語では、下で理由が出ます。
    if let trial = trial as? any JoinsSubjectWithDo.Type { return trial.apply(subject, predicate) }
    if S.Referent.self == Thing.self {
      return try require(demand, "_FitsThing", trial as? any JoinsThing.Type, at: .subject).apply(subject, predicate)
    }
    if S.Number.self == Plural.self {
      return try require(demand, "_FitsManyPeople", trial as? any JoinsManyPeople.Type, at: .subject).apply(subject, predicate)
    }
    return try require(demand, "_FitsOnePerson", trial as? any JoinsOnePerson.Type, at: .subject).apply(subject, predicate)
  }

  // MARK: - ドットで付けるもの

  private func addAdverb<C: PlainClause>(to clause: C) throws(Rejection) -> any PlainClause {
    guard let adverb = value(.adverb, Choices.adverbs) else { return clause }
    func manner(_ adverb: some MannerAdverb) -> any PlainClause { clause.manner(adverb) }
    func final(_ adverb: some FinalMannerAdverb) -> any PlainClause { clause.manner(adverb) }
    func frequency(_ adverb: some FrequencyAdverb) -> any PlainClause { clause.frequency(adverb) }
    func place(_ adverb: some PlaceAdverb) -> any PlainClause { clause.place(adverb) }

    if let adverb = adverb as? any MannerAdverb { return manner(adverb) }
    if let adverb = adverb as? any FinalMannerAdverb { return final(adverb) }
    if let adverb = adverb as? any FrequencyAdverb { return frequency(adverb) }
    if let adverb = adverb as? any DirectionAdverb {
      return try require(
        C.Head.self, "TakesDirectionAdverb", Moving<C>.self as? any TakesDirection.Type, at: .adverb,
        otherwise: libraryMessages["Home: PlaceAdverb"]
      ).apply(clause, adverb)
    }
    let word = try require(Swift.type(of: adverb), "PlaceAdverb", adverb as? any PlaceAdverb, at: .adverb)
    return place(word)
  }

  private func finish<C: PlainClause>(_ clause: C) throws(Rejection) -> any Sentence {
    value(.perfect, Choices.perfects) ? try negate(clause.perfect()) : try negate(clause)
  }

  private func negate<C: Clause>(_ clause: C) throws(Rejection) -> any Sentence
  where C.Saturation == Complete, C.Finiteness == UnstatedTense, C.Polarity == Affirmative {
    switch value(.negative, Choices.negatives) {
    case .none: try ask(clause)
    case .full: try ask(clause.negative())
    case .contracted: try ask(clause.negative(.contracted))
    }
  }

  private func ask<C: Clause>(_ clause: C) throws(Rejection) -> any Sentence
  where C.Saturation == Complete, C.Finiteness == UnstatedTense {
    let isQuestion = value(.question, Choices.questions)
    if let modal = value(.modal, Choices.modals) {
      if case .unstated = value(.tense, Choices.tenses) {} else {
        // Finiteness はもう UnstatedTense ではないので、.modal は使えません。
        throw Rejection(message: Explanation.modalAfterTense, type: "UnstatedTense", rule: "DecidedFiniteness", slot: .modal)
      }
      func add(_ modal: some Modal) -> any Sentence {
        isQuestion ? clause.question().modal(modal) : clause.modal(modal)
      }
      return add(modal)
    }
    func add(_ tense: some Tense) -> any Sentence {
      isQuestion ? clause.question().tense(tense) : clause.tense(tense)
    }
    func present(_ time: some PresentTime & Adverb) -> any Sentence { add(Present(time)) }
    func past(_ time: some PastTime & Adverb) -> any Sentence { add(Past(time)) }

    switch value(.tense, Choices.tenses) {
    case .unstated:
      return isQuestion ? clause.question() : clause._structure
    case .present(let time):
      let time = try require(Swift.type(of: time), "PresentTime", time as? any PresentTime & Adverb, at: .tense)
      return present(time)
    case .past(nil):
      return add(Past())
    case .past(let time?):
      let time = try require(Swift.type(of: time), "PastTime", time as? any PastTime & Adverb, at: .tense)
      return past(time)
    }
  }
}

extension Selection {
  /// 文を作ります。文法に合わなければ、理由を返します。
  public func compose() -> Result<Composed, Rejection> {
    do throws(Rejection) {
      let sentence = try Composer(selection: self).compose()
      return .success(Composed(rendering: sentence.render(), type: String(describing: Swift.type(of: sentence as Any))))
    } catch {
      return .failure(error)
    }
  }

  /// 文法に合わない理由だけを調べます。英文は作りません。
  func rejection() -> Rejection? {
    do throws(Rejection) {
      _ = try Composer(selection: self).compose()
      return nil
    } catch {
      return error
    }
  }
}
