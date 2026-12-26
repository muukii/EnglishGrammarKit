struct EnvironmentClause<Content: Clause>: Clause {
  typealias Saturation = Content.Saturation

  let content: Content
  let transform: @Sendable (inout GrammarEnvironment) -> Void

  var body: Self { self }

  func _resolve(in environment: GrammarEnvironment) -> ResolvedClause {
    var environment = environment
    transform(&environment)
    return content._resolve(in: environment)
  }
}

struct AdjunctClause<Content: Clause, Saturation: SentenceKit.Saturation>: Clause {
  let content: Content
  let adjunct: @Sendable (GrammarEnvironment) -> ResolvedAdjunct

  var body: Self { self }

  func _resolve(in environment: GrammarEnvironment) -> ResolvedClause {
    var clause = content._resolve(in: environment)
    clause.adjuncts.append(adjunct(environment))
    return clause
  }
}

extension Clause {
  func environment(
    _ transform: @escaping @Sendable (inout GrammarEnvironment) -> Void
  ) -> some Clause<Saturation> {
    EnvironmentClause(content: self, transform: transform)
  }

  func adjunct(
    _ adjunct: @escaping @Sendable (GrammarEnvironment) -> ResolvedAdjunct
  ) -> some Clause<Saturation> {
    AdjunctClause<Self, Saturation>(content: self, adjunct: adjunct)
  }
}

// MARK: - Tense, negation, questions

extension Clause {
  /// Also reaches the relative clauses inside, unless they set their own tense.
  public func tense(_ tense: Tense) -> some Clause<Saturation> {
    environment { $0.tense = tense }
  }

  /// "did not go", or "didn't go" with `.contracted`.
  public func negative(_ style: NegationStyle = .full) -> some Clause<Saturation> {
    environment { $0.polarity = .negative(style) }
  }
}

extension Clause where Saturation == Complete {
  /// "Did she go?"
  public func question() -> some Clause<Complete> {
    environment { $0.mood = .yesNoQuestion }
  }
}

// MARK: - Adverbs

extension Clause {
  /// "She **quickly** picked up the phone." / "She picked up the phone **quickly**."
  public func manner(
    _ adverb: MannerAdverb,
    at position: MannerAdverb.Position = .beforeVerb
  ) -> some Clause<Saturation> {
    adjunct { _ in
      switch position {
      case .beforeVerb: .mannerBeforeVerb(adverb.text)
      case .end: .mannerAtEnd(adverb.text)
      }
    }
  }

  /// "She worked **hard**." These adverbs can't go before the verb.
  public func manner(_ adverb: FinalMannerAdverb) -> some Clause<Saturation> {
    adjunct { _ in .mannerAfterObject(adverb.text) }
  }

  /// "She **always** goes", "She is **always** busy"
  public func frequency(_ adverb: FrequencyAdverb) -> some Clause<Saturation> {
    adjunct { _ in .frequency(adverb.text) }
  }

  /// "She went **home**."
  public func place(_ adverb: PlaceAdverb) -> some Clause<Saturation> {
    adjunct { _ in .place(adverb.text) }
  }
}

// MARK: - Prepositional phrases

extension Clause {
  /// Attaches the phrase to the verb: "left the phone on the table".
  public func prepositional(_ phrase: PrepositionalPhrase) -> some Clause<Saturation> {
    adjunct { .prepositionalPhrase(phrase.resolve(in: $0)) }
  }

  public func to(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Clause<Saturation> {
    prepositional(.to(object))
  }
  public func on(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Clause<Saturation> {
    prepositional(.on(object))
  }
  public func `in`(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Clause<Saturation> {
    prepositional(.in(object))
  }
  public func at(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Clause<Saturation> {
    prepositional(.at(object))
  }
  public func from(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Clause<Saturation> {
    prepositional(.from(object))
  }
  public func with(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Clause<Saturation> {
    prepositional(.with(object))
  }
  public func `for`(_ object: some Nominal<some ArgumentForm, some ReferentKind>) -> some Clause<Saturation> {
    prepositional(.for(object))
  }

  /// "go to school", "work at school"
  public func to(_ place: some ActivityPlace) -> some Clause<Saturation> { prepositional(.to(place)) }
  public func at(_ place: some ActivityPlace) -> some Clause<Saturation> { prepositional(.at(place)) }
  public func from(_ place: some ActivityPlace) -> some Clause<Saturation> { prepositional(.from(place)) }
}

extension Clause where Saturation == Complete {
  /// "the table (that) he left the phone **on**"
  private func stranded(_ preposition: Preposition) -> some Clause<MissingObject> {
    AdjunctClause<Self, MissingObject>(content: self) {
      .prepositionalPhrase(ResolvedPrepositionalPhrase(preposition: preposition, object: .gap(in: $0)))
    }
  }

  public func to(_ gap: Gap<some ReferentKind>) -> some Clause<MissingObject> { stranded(.to) }
  public func on(_ gap: Gap<some ReferentKind>) -> some Clause<MissingObject> { stranded(.on) }
  public func `in`(_ gap: Gap<some ReferentKind>) -> some Clause<MissingObject> { stranded(.in) }
  public func at(_ gap: Gap<some ReferentKind>) -> some Clause<MissingObject> { stranded(.at) }
  public func from(_ gap: Gap<some ReferentKind>) -> some Clause<MissingObject> { stranded(.from) }
  public func with(_ gap: Gap<some ReferentKind>) -> some Clause<MissingObject> { stranded(.with) }
  public func `for`(_ gap: Gap<some ReferentKind>) -> some Clause<MissingObject> { stranded(.for) }
}
