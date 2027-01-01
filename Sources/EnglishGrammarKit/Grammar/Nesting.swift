// 入れ子で書く形。中心の語が必要とする部品を、{ } の中に書きます。
//
//     She {
//       PickUp {
//         The {
//           Phone().old()
//         }
//       }
//     }
//     .tense(.past)
//
// - { } の中: ないと成り立たない部品。主語には述語、動詞には目的語や補語、限定詞には名詞
// - ドット: 外せる修飾語と、時制、否定、疑問
//
// 文の構造が、そのまま字下げになります。
//
// Each kind of word has only one function that takes a closure. Its result builder picks the pattern, after the
// parts inside are known. With one function per pattern instead, the compiler would read the inside once for each,
// and that multiplies with every level.

// MARK: - 主語の中に、述語を書く

/// A predicate that was checked against its subject.
///
/// `Phrase` stands for the whole phrase. With its parts as separate parameters, Swift 6.0 can't type
/// `x = She { Eat().perfect() }` when it knows the type of `x`.
public struct _Predicated<Subject: SubjectPosition, Phrase: VerbHeaded, State: Saturation>: Sendable {
  let phrase: Phrase
}

/// The polarity and aspect of a predicate that doesn't compile.
///
/// It isn't `Affirmative`, so a second `.negative()` outside can't take the predicate itself for the mistake.
public enum _Undecided: Polarity, Aspect {
  public static func _decide(_ environment: inout _GrammarEnvironment) {}
}

extension SubjectPosition {
  /// 述語を中に書いて、節にします。
  ///
  /// - 正: She buys a gift.
  ///
  ///   ```swift
  ///   She {
  ///     Buy {
  ///       A {
  ///         Gift()
  ///       }
  ///     }
  ///   }
  ///   ```
  /// - 誤: 可算名詞の単数は、まだ主語になれない
  ///
  ///   ```swift
  ///   Phone {
  ///     Be {
  ///       Old()
  ///     }
  ///   }
  ///   ```
  public func callAsFunction<P: VerbHeaded, State: Saturation>(
    @_PredicateBuilder _ predicate: () -> _Predicated<Self, P, State>
  ) -> PredicateClause<Self, P, State> { joined(with: predicate().phrase) }

  /// 述語を中に書いて、節にします。主語が長いときの形です。
  ///
  /// `The { … }` のすぐ後ろには、Swiftの構文で `{ }` を続けられないので、間に `predicate` と書きます。
  ///
  /// - 正: The old phone is great.
  ///
  ///   ```swift
  ///   The {
  ///     Phone().old()
  ///   }
  ///   .predicate {
  ///     Be {
  ///       Great()
  ///     }
  ///   }
  ///   ```
  public func predicate<P: VerbHeaded, State: Saturation>(
    @_PredicateBuilder _ predicate: () -> _Predicated<Self, P, State>
  ) -> PredicateClause<Self, P, State> { joined(with: predicate().phrase) }
}

extension _BareSingular {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction<P: VerbHeaded>(
    _ predicate: () -> P
  ) -> PredicateClause<FormalIt, P, P.Saturation.WithSubject> where P.Saturation: _PredicateState { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func predicate<P: VerbHeaded>(
    _ predicate: () -> P
  ) -> PredicateClause<FormalIt, P, P.Saturation.WithSubject> where P.Saturation: _PredicateState { fatalError() }
}

public typealias _NotPredicated<S: SubjectPosition> =
  _Predicated<S, SubjectPredicate<Nonfinite, Unspoken, _NoPhrase, _Undecided, _Undecided, Subjectless>, Complete>

@resultBuilder
public enum _PredicateBuilder {
  @_disfavoredOverload
  public static func buildBlock<S: Nominal, P: VerbHeaded>(_ phrase: P) -> _Predicated<S, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState, P.Predicate._SubjectDemand == _AnySubject { _Predicated(phrase: phrase) }

  public static func buildBlock<S: Nominal, P: VerbHeaded>(_ phrase: P) -> _Predicated<S, P, P.Saturation.WithSubject>
  where S.Referent == Person, S.Number == Singular, P.Saturation: _PredicateState, P.Predicate._SubjectDemand: _FitsOnePerson { _Predicated(phrase: phrase) }

  public static func buildBlock<A: Antecedent, P: VerbHeaded>(_ phrase: P) -> _Predicated<Gap<A>, P, MissingSubject<A>>
  where A.Referent == Person, A.Number == Singular, P.Saturation: _GapPredicateState, P.Predicate._SubjectDemand: _FitsOnePerson { _Predicated(phrase: phrase) }

  public static func buildBlock<S: Nominal, P: VerbHeaded>(_ phrase: P) -> _Predicated<S, P, P.Saturation.WithSubject>
  where S.Referent == Person, S.Number == Plural, P.Saturation: _PredicateState, P.Predicate._SubjectDemand: _FitsManyPeople { _Predicated(phrase: phrase) }

  public static func buildBlock<A: Antecedent, P: VerbHeaded>(_ phrase: P) -> _Predicated<Gap<A>, P, MissingSubject<A>>
  where A.Referent == Person, A.Number == Plural, P.Saturation: _GapPredicateState, P.Predicate._SubjectDemand: _FitsManyPeople { _Predicated(phrase: phrase) }

  public static func buildBlock<S: Nominal, P: VerbHeaded>(_ phrase: P) -> _Predicated<S, P, P.Saturation.WithSubject>
  where S.Referent == Thing, P.Saturation: _PredicateState, P.Predicate._SubjectDemand: _FitsThing { _Predicated(phrase: phrase) }

  public static func buildBlock<A: Antecedent, P: VerbHeaded>(_ phrase: P) -> _Predicated<Gap<A>, P, MissingSubject<A>>
  where A.Referent == Thing, P.Saturation: _GapPredicateState, P.Predicate._SubjectDemand: _FitsThing { _Predicated(phrase: phrase) }

  public static func buildBlock<P: VerbHeaded>(_ phrase: P) -> _Predicated<FormalIt, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState, P.Predicate._SubjectDemand: _FitsFormalIt { _Predicated(phrase: phrase) }

  // as quickly as he can
  public static func buildBlock<S: Nominal, M: Modal>(_ modal: M) -> _Predicated<S, _ModalAlone<M>, OmitsVerbPhrase>
  { _Predicated(phrase: _ModalAlone(modal: modal)) }

  @_disfavoredOverload
  @available(*, unavailable, message: "主語や .predicate の { } の中には、述語になる動詞句を書きます: She { Sleep() }")
  public static func buildBlock<S: SubjectPosition>() -> _NotPredicated<S> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "主語や .predicate の { } の中には、述語になる動詞句を書きます: She { Sleep() }")
  public static func buildBlock<S: SubjectPosition, X>(_ part: X) -> _NotPredicated<S> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "述語は1つだけです。and や but でつなぐのは、主語のある文どうしです")
  public static func buildBlock<S: SubjectPosition, X, Y>(_ first: X, _ second: Y, _ rest: Any...) -> _NotPredicated<S> { fatalError() }
}

// MARK: - 動詞の中に、目的語や補語を書く

/// The parts that a verb needs, arranged in a sentence pattern that the verb takes.
public struct _Parts<V: Verb, Pattern: SentencePattern, State: LacksSubject>: Sendable {
  let pattern: Pattern

  init(_ pattern: Pattern) { self.pattern = pattern }
}

extension Verb {
  /// 目的語や補語を中に書いて、動詞句にします。
  ///
  /// 2つ必要な動詞には、英語の語順で2つ並べます。どの文型になるかは、動詞と、中に書いたもので決まります。
  ///
  /// ```swift
  /// // SVO   like music
  /// Like {
  ///   Music()
  /// }
  ///
  /// // SVOO  give him a book
  /// Give {
  ///   He()
  ///   A {
  ///     Book()
  ///   }
  /// }
  ///
  /// // SVOC  make him happy
  /// Make {
  ///   He()
  ///   Happy()
  /// }
  ///
  /// // SVA   listen to music
  /// Listen {
  ///   To {
  ///     Music()
  ///   }
  /// }
  ///
  /// // SVOA  put it on the table
  /// Put {
  ///   It()
  ///   On {
  ///     The {
  ///       Table()
  ///     }
  ///   }
  /// }
  /// ```
  public func callAsFunction<Pattern, State>(
    @_PartsBuilder _ parts: () -> _Parts<Self, Pattern, State>
  ) -> VerbFrame<Self, Pattern, State> { VerbFrame(parts().pattern) }
}

/// Finds the sentence pattern for the parts inside a verb. `V` is the verb.
@resultBuilder
public enum _PartsBuilder {
  // MARK: 1つ

  // be busy
  public static func buildBlock<V: LinkingVerb, C: AdjectivePhrase>(_ part: C) -> _Parts<V, SVC<C>, Subjectless>
  { _Parts(SVC(complement: part)) }

  // be a teacher
  public static func buildBlock<V: NominalLinkingVerb, C: NounPhrase>(_ part: C) -> _Parts<V, SVC<C>, Subjectless>
  { _Parts(SVC(complement: part)) }

  // what it is ▢
  public static func buildBlock<V: NominalLinkingVerb, A: Antecedent>(_ part: Gap<A>) -> _Parts<V, SVC<Gap<A>>, SubjectlessMissingComplement<A>>
  { _Parts(SVC(complement: part)) }

  // be to buy a gift
  public static func buildBlock<C: VerbalPhrase & Nominal & Complement>(_ part: C) -> _Parts<BeVerb, SVC<C>, Subjectless>
  { _Parts(SVC(complement: part)) }

  // be on the table
  public static func buildBlock<P: PlacePhrase>(_ part: P) -> _Parts<BeVerb, SVA<Place<P>>, Subjectless>
  { _Parts(SVA(phrase: Place(phrase: part))) }

  // the table that the phone is on ▢
  public static func buildBlock<P: PlacePreposition, A: Antecedent>(_ part: PrepositionalPhrase<P, Gap<A>>) -> _Parts<BeVerb, SVA<Place<PrepositionalPhrase<P, Gap<A>>>>, SubjectlessMissingObject<A>>
  { _Parts(SVA(phrase: Place(phrase: part))) }

  // like music. Disfavored, so that `Look { A { Teacher() } }` gets the message about complements.
  @_disfavoredOverload
  public static func buildBlock<V: TransitiveVerb, O: NounPhrase>(_ part: O) -> _Parts<V, SVO<O>, Subjectless>
  { _Parts(SVO(object: part)) }

  // a book to read ▢
  public static func buildBlock<V: TransitiveVerb, A: Antecedent>(_ part: Gap<A>) -> _Parts<V, SVO<Gap<A>>, SubjectlessMissingObject<A>>
  { _Parts(SVO(object: part)) }

  // enjoy buying gifts
  public static func buildBlock<V: TakesGerund, C: VerbPhrase>(_ part: Gerund<C>) -> _Parts<V, SVO<Gerund<C>>, Subjectless>
  { _Parts(SVO(object: part)) }

  // want to buy a gift
  public static func buildBlock<V: TakesToInfinitive, C: VerbPhrase>(_ part: ToInfinitive<C>) -> _Parts<V, SVO<ToInfinitive<C>>, Subjectless>
  { _Parts(SVO(object: part)) }

  // help carry the box
  public static func buildBlock<V: TakesBareInfinitiveObject, C: VerbPhrase>(_ part: C) -> _Parts<V, SVO<BareInfinitive<C>>, Subjectless>
  where C.Saturation == Subjectless, C.Aspect == SimpleAspect { _Parts(SVO(object: BareInfinitive(content: part))) }

  @available(*, unavailable, message: "動詞の後ろに続ける原形は、完了形にしません: help carry it, watch him open it")
  public static func buildBlock<V: TakesBareInfinitiveObject, C: VerbPhrase>(_ part: C) -> _Parts<V, SVO<BareInfinitive<C>>, Subjectless>
  where C.Saturation == Subjectless, C.Aspect: _IsPerfect { fatalError() }

  // listen to music
  public static func buildBlock<V: TakesObjectWithTo, O: PrepositionObject>(_ part: To<O>) -> _Parts<V, SVA<To<O>>, Subjectless>
  { _Parts(SVA(phrase: part)) }

  // music to listen to ▢
  public static func buildBlock<V: TakesObjectWithTo, A: Antecedent>(_ part: To<Gap<A>>) -> _Parts<V, SVA<To<Gap<A>>>, SubjectlessMissingObject<A>>
  { _Parts(SVA(phrase: part)) }

  // get to school
  public static func buildBlock<P: ActivityPlaceNoun>(_ part: To<P>) -> _Parts<GetVerb, SVA<To<P>>, Subjectless>
  { _Parts(SVA(phrase: part)) }

  // wait for him
  public static func buildBlock<V: TakesObjectWithFor, O: PrepositionObject>(_ part: For<O>) -> _Parts<V, SVA<For<O>>, Subjectless>
  { _Parts(SVA(phrase: part)) }

  // a friend to wait for ▢
  public static func buildBlock<V: TakesObjectWithFor, A: Antecedent>(_ part: For<Gap<A>>) -> _Parts<V, SVA<For<Gap<A>>>, SubjectlessMissingObject<A>>
  { _Parts(SVA(phrase: part)) }

  // look at him
  public static func buildBlock<V: TakesObjectWithAt, O: PrepositionObject>(_ part: At<O>) -> _Parts<V, SVA<At<O>>, Subjectless>
  { _Parts(SVA(phrase: part)) }

  // a movie to look at ▢
  public static func buildBlock<V: TakesObjectWithAt, A: Antecedent>(_ part: At<Gap<A>>) -> _Parts<V, SVA<At<Gap<A>>>, SubjectlessMissingObject<A>>
  { _Parts(SVA(phrase: part)) }

  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public static func buildBlock<V: Verb, N: _BareSingular>(_ part: N) -> _Parts<V, SV, Subjectless>
  { fatalError() }

  // MARK: 2つ

  // give him a book
  public static func buildBlock<V: DitransitiveVerb, I: NounPhrase, D: NounPhrase>(_ first: I, _ second: D) -> _Parts<V, SVOO<I, D>, Subjectless>
  where V._TakesNounComplement == _No, D.Form: DirectObjectForm { _Parts(SVOO(indirectObject: first, directObject: second)) }

  // a book to give him ▢
  public static func buildBlock<V: DitransitiveVerb, I: NounPhrase, A: Antecedent>(_ first: I, _ second: Gap<A>) -> _Parts<V, SVOO<I, Gap<A>>, SubjectlessMissingObject<A>>
  { _Parts(SVOO(indirectObject: first, directObject: second)) }

  // call him a teacher
  public static func buildBlock<V: ComplexTransitiveVerb, O: NounPhrase, C: NounPhrase>(_ first: O, _ second: C) -> _Parts<V, SVOC<O, C>, Subjectless>
  where V._TakesTwoObjects == _No, C.Referent == Person, O.Number == C.Number { _Parts(SVOC(object: first, complement: second)) }

  // call them a team
  public static func buildBlock<V: ComplexTransitiveVerb, O: NounPhrase, C: NounPhrase>(_ first: O, _ second: C) -> _Parts<V, SVOC<O, C>, Subjectless>
  where V._TakesTwoObjects == _No, C.Referent == Thing { _Parts(SVOC(object: first, complement: second)) }

  @available(*, unavailable, message: "名詞が2つ並ぶと、SVOO（彼に先生を作る）か SVOC（彼を先生にする）か決まりません。Make(indirectObject:directObject:) か Make(object:complement:) で書き分けます")
  public static func buildBlock<V: DitransitiveVerb & ComplexTransitiveVerb, O: NounPhrase, C: NounPhrase>(_ first: O, _ second: C) -> _Parts<V, SVOO<O, C>, Subjectless>
  { fatalError() }

  // the man that she made ▢ a teacher
  public static func buildBlock<V: ComplexTransitiveVerb, A: Antecedent, C: NounPhrase>(_ first: Gap<A>, _ second: C) -> _Parts<V, SVOC<Gap<A>, C>, SubjectlessMissingObject<A>>
  where C.Referent == Person, A.Number == C.Number { _Parts(SVOC(object: first, complement: second)) }

  // the men that she made ▢ a team
  public static func buildBlock<V: ComplexTransitiveVerb, A: Antecedent, C: NounPhrase>(_ first: Gap<A>, _ second: C) -> _Parts<V, SVOC<Gap<A>, C>, SubjectlessMissingObject<A>>
  where C.Referent == Thing { _Parts(SVOC(object: first, complement: second)) }

  // make him happy
  public static func buildBlock<V: ComplexTransitiveVerb, O: NounPhrase, C: AdjectivePhrase>(_ first: O, _ second: C) -> _Parts<V, SVOC<O, C>, Subjectless>
  { _Parts(SVOC(object: first, complement: second)) }

  // the man that she made ▢ happy
  public static func buildBlock<V: ComplexTransitiveVerb, A: Antecedent, C: AdjectivePhrase>(_ first: Gap<A>, _ second: C) -> _Parts<V, SVOC<Gap<A>, C>, SubjectlessMissingObject<A>>
  { _Parts(SVOC(object: first, complement: second)) }

  // make buying gifts stressful
  public static func buildBlock<V: ComplexTransitiveVerb, O: VerbPhrase, C: AdjectivePhrase>(_ first: Gerund<O>, _ second: C) -> _Parts<V, SVOC<Gerund<O>, C>, Subjectless>
  { _Parts(SVOC(object: first, complement: second)) }

  // call buying gifts a problem
  public static func buildBlock<V: ComplexTransitiveVerb, O: VerbPhrase, C: NounPhrase>(_ first: Gerund<O>, _ second: C) -> _Parts<V, SVOC<Gerund<O>, C>, Subjectless>
  where C.Referent == Thing { _Parts(SVOC(object: first, complement: second)) }

  // watch him open the box
  public static func buildBlock<V: TakesBareInfinitive, O: NounPhrase, C: VerbPhrase>(_ first: O, _ second: C) -> _Parts<V, SVOC<O, BareInfinitive<C>>, Subjectless>
  where C.Saturation == Subjectless, C.Aspect == SimpleAspect { _Parts(SVOC(object: first, complement: BareInfinitive(content: second))) }

  // the man that she watched ▢ open the box
  public static func buildBlock<V: TakesBareInfinitive, A: Antecedent, C: VerbPhrase>(_ first: Gap<A>, _ second: C) -> _Parts<V, SVOC<Gap<A>, BareInfinitive<C>>, SubjectlessMissingObject<A>>
  where C.Saturation == Subjectless, C.Aspect == SimpleAspect { _Parts(SVOC(object: first, complement: BareInfinitive(content: second))) }

  @available(*, unavailable, message: "動詞の後ろに続ける原形は、完了形にしません: help carry it, watch him open it")
  public static func buildBlock<V: TakesBareInfinitive, O: _Argument, C: VerbPhrase>(_ first: O, _ second: C) -> _Parts<V, SVOC<O, BareInfinitive<C>>, Subjectless>
  where C.Saturation == Subjectless, C.Aspect: _IsPerfect { fatalError() }

  // give a book to him
  public static func buildBlock<V: GiveTypeVerb, O: NounPhrase, R: NounPhrase>(_ first: O, _ second: To<R>) -> _Parts<V, SVOA<O, To<R>>, Subjectless>
  { _Parts(SVOA(object: first, phrase: second)) }

  // a book to give ▢ to him
  public static func buildBlock<V: GiveTypeVerb, A: Antecedent, R: NounPhrase>(_ first: Gap<A>, _ second: To<R>) -> _Parts<V, SVOA<Gap<A>, To<R>>, SubjectlessMissingObject<A>>
  { _Parts(SVOA(object: first, phrase: second)) }

  // a friend to give a book to ▢
  public static func buildBlock<V: GiveTypeVerb, O: NounPhrase, A: Antecedent>(_ first: O, _ second: To<Gap<A>>) -> _Parts<V, SVOA<O, To<Gap<A>>>, SubjectlessMissingObject<A>>
  { _Parts(SVOA(object: first, phrase: second)) }

  // put it on the table
  public static func buildBlock<V: PlacementVerb, O: NounPhrase, P: PlacePhrase>(_ first: O, _ second: P) -> _Parts<V, SVOA<O, Place<P>>, Subjectless>
  { _Parts(SVOA(object: first, phrase: Place(phrase: second))) }

  // a phone to put ▢ on the table
  public static func buildBlock<V: PlacementVerb, A: Antecedent, P: PlacePhrase>(_ first: Gap<A>, _ second: P) -> _Parts<V, SVOA<Gap<A>, Place<P>>, SubjectlessMissingObject<A>>
  { _Parts(SVOA(object: first, phrase: Place(phrase: second))) }

  // the table that she put it on ▢
  public static func buildBlock<V: PlacementVerb, O: NounPhrase, P: PlacePreposition, A: Antecedent>(_ first: O, _ second: PrepositionalPhrase<P, Gap<A>>) -> _Parts<V, SVOA<O, Place<PrepositionalPhrase<P, Gap<A>>>>, SubjectlessMissingObject<A>>
  { _Parts(SVOA(object: first, phrase: Place(phrase: second))) }

  // It is great to watch movies.
  public static func buildBlock<V: TakesFormalSubject, C: _ActionDescription, R: VerbPhrase>(_ first: C, _ second: ToInfinitive<R>) -> _Parts<V, FormalSVC<C, R>, NeedsFormalSubject>
  where R.Saturation == Subjectless { _Parts(FormalSVC(complement: first, realSubject: second)) }

  // as soon as it is possible
  public static func buildBlock<V: TakesFormalSubject, C: DescribesPossibility>(_ first: C, _ second: OmittedToInfinitive) -> _Parts<V, FormalSVC<C, OmittedVerbPhrase>, SubjectlessOmittingRealSubject>
  { _Parts(FormalSVC(complement: first, realSubject: ToInfinitive(modifier: VerbFrame(SV())))) }

  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public static func buildBlock<V: Verb, N: _BareSingular, X: Sendable>(_ first: N, _ second: X) -> _Parts<V, SV, Subjectless>
  { fatalError() }

  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public static func buildBlock<V: Verb, X: _Argument, N: _BareSingular>(_ first: X, _ second: N) -> _Parts<V, SV, Subjectless>
  { fatalError() }

  // MARK: 動詞に合わないもの

  @_disfavoredOverload
  @available(*, unavailable, message: "{ } の中に、この動詞が必要とする目的語か補語を書きます")
  public static func buildBlock<V: Verb>() -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "この動詞は、動名詞を目的語に取りません。取れるのは enjoy や like などです")
  public static func buildBlock<V: Verb, C: VerbPhrase>(_ part: Gerund<C>) -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "この動詞は、to 不定詞を目的語に取りません。取れるのは want や like などです")
  public static func buildBlock<V: Verb, C: VerbPhrase>(_ part: ToInfinitive<C>) -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "この動詞のすぐ後ろに、動詞の原形は続けられません。続けられるのは help です。want は ToInfinitive { … }、enjoy は Gerund { … } にします")
  public static func buildBlock<V: Verb, C: VerbPhrase>(_ part: C) -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "この動詞の中に、これは置けません。目的語や補語に何を取れるかは、動詞の protocol で決まります")
  public static func buildBlock<V: Verb, X>(_ part: X) -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "この動詞は、第4文型 SVOO でも第5文型 SVOC でも使えません")
  public static func buildBlock<V: Verb, O: _Argument, X: NounPhrase>(_ first: O, _ second: X) -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "この動詞は、第5文型 SVOC では使えません")
  public static func buildBlock<V: Verb, O: _Argument, C: AdjectivePhrase>(_ first: O, _ second: C) -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "この動詞の目的語のあとに、動詞の原形は続けられません。続けられるのは see や make、help などです")
  public static func buildBlock<V: Verb, O: _Argument, C: VerbPhrase>(_ first: O, _ second: C) -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "目的語のあとに続けられるのは、動詞の原形です: watch him open it。help him to open it や want her to go の形は、まだ書けません")
  public static func buildBlock<V: Verb, O: _Argument, C: VerbPhrase>(_ first: O, _ second: ToInfinitive<C>) -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "この動詞は、この2つの組み合わせを取りません。何を取れるかは、動詞の protocol で決まります")
  public static func buildBlock<V: Verb, X, Y>(_ first: X, _ second: Y) -> _Parts<V, SV, Subjectless> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "動詞が必要とするものは、多くても2つです。修飾語は { } の外に、ドットで付けます")
  public static func buildBlock<V: Verb, X, Y, Z>(_ first: X, _ second: Y, _ third: Z, _ rest: Any...) -> _Parts<V, SV, Subjectless> { fatalError() }
}
