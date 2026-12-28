// What the modifiers wrap their content in.

/// Wraps a noun phrase and changes how it resolves.
struct ModifiedNounPhrase<Content: NounPhrase, Form: NounForm, Number: GrammaticalNumber>: NounPhrase {
  typealias Referent = Content.Referent

  let content: Content
  let resolve: @Sendable (Content, _GrammarEnvironment) -> _ResolvedNounPhrase

  var body: Self { self }

  func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    resolve(content, environment)
  }
}

extension NounPhrase {
  /// Resolves the content first, then edits the result.
  func attaching<NewForm: NounForm>(
    _: NewForm.Type,
    _ attach: @escaping @Sendable (inout _ResolvedNounPhrase, _GrammarEnvironment) -> Void
  ) -> some NounPhrase<NewForm, Number, Referent> {
    ModifiedNounPhrase<Self, NewForm, Number>(content: self) { content, environment in
      var phrase = content._resolve(in: environment)
      attach(&phrase, environment)
      return phrase
    }
  }
}

/// Sets a value for everything inside.
struct EnvironmentClause<Content: Clause, Saturation: SentenceKit.Saturation>: Clause {
  typealias Head = Content.Head

  let content: Content
  let transform: @Sendable (inout _GrammarEnvironment) -> Void

  var body: Self { self }

  func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    transform(&environment)
    return content._resolve(in: environment)
  }
}

/// Attaches something that the sentence would survive without.
struct AdjunctClause<Content: Clause, Saturation: SentenceKit.Saturation>: Clause {
  typealias Head = Content.Head

  let content: Content
  let adjunct: @Sendable (_GrammarEnvironment) -> ResolvedAdjunct

  var body: Self { self }

  func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var clause = content._resolve(in: environment)
    clause.adjuncts.append(adjunct(environment))
    return clause
  }
}

extension Clause {
  func environment(
    _ transform: @escaping @Sendable (inout _GrammarEnvironment) -> Void
  ) -> some Clause<Head, Saturation> {
    EnvironmentClause<Self, Saturation>(content: self, transform: transform)
  }

  func adjunct(_ adjunct: ResolvedAdjunct) -> some Clause<Head, Saturation> {
    AdjunctClause<Self, Saturation>(content: self) { _ in adjunct }
  }

  func prepositional(
    _ preposition: PrepositionWord,
    _ object: some NounPhrase
  ) -> some Clause<Head, Saturation> {
    AdjunctClause<Self, Saturation>(content: self) { environment in
      .prepositionalPhrase(ResolvedPrepositionalPhrase(preposition, object, in: environment))
    }
  }

  /// A preposition that lost its object: "the table that he left the phone on".
  func stranded<A: Antecedent>(
    _ preposition: PrepositionWord,
    _: Gap<A>
  ) -> some Clause<Head, MissingObject<A>> {
    AdjunctClause<Self, MissingObject<A>>(content: self) { environment in
      .prepositionalPhrase(ResolvedPrepositionalPhrase(preposition: preposition, object: .gap(in: environment)))
    }
  }
}

/// Turns a clause into a question. The result is finished, so it can't get a gap afterwards.
struct QuestionClause<Content: Clause>: Clause {
  typealias Head = Content.Head
  typealias Saturation = Question

  let content: Content
  let mood: Mood

  var body: Self { self }

  func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    environment.mood = mood
    environment.antecedent = .thirdSingular
    return content._resolve(in: environment)
  }
}
