// 動詞の枠。動詞は、目的語などを受け取って動詞句になります。
//
//     Buy(object: Gift().a())                  動詞句
//     Buy(subject: She(), object: Gift().a())  主語も一緒に渡すと、節
//
// どの引数を取れるかは、動詞の分類（VerbClasses.swift）で決まります。
// 文型ごとに、主語のある形、目的語が空いた形、主語のない形があります。

/// 動詞の枠に、必要な目的語や補語が入った動詞句。
///
/// - `Head`: 動詞
/// - `Pattern`: 文型と、そこに入っているもの（``SentencePattern``）
/// - `Saturation`: 必要なものがそろっているか（``EnglishGrammarKit/Saturation``）
///
/// 枠の形は動詞が決めます。準拠している protocol で、使える引数が決まります。
///
/// | 文型 | 型 | 動詞 | 引数 |
/// |---|---|---|---|
/// | 第1文型 SV | ``SV`` | ``IntransitiveVerb`` | なし |
/// | 第2文型 SVC | ``SVC`` | ``LinkingVerb`` | `complement:` |
/// | 第3文型 SVO | ``SVO`` | ``TransitiveVerb`` | `object:` |
/// | 第4文型 SVOO | ``SVOO`` | ``DitransitiveVerb`` | `indirectObject:directObject:` |
/// | 第4文型を第3文型に | ``SVOA`` | ``GiveTypeVerb`` | `object:to:` |
/// | 第5文型 SVOC | ``SVOC`` | ``ComplexTransitiveVerb`` | `object:complement:` |
/// | 第5文型で C が原形 | ``SVOC`` | ``TakesBareInfinitive`` | `object:complement:` |
/// | 形式主語 | ``FormalSVC`` | ``TakesFormalSubject`` | `complement:to:` |
/// | 前置詞で相手を取る | ``SVA`` | ``PrepositionalVerb`` | `to:` / `for:` / `at:` |
/// | 場所も必要 | ``SVOA`` | ``PlacementVerb`` | `object:place:` |
///
/// 主語は `.predicate` の前に書くか、`subject:` で先頭に渡します。どちらでも同じ型の節（``SubjectPredicate``）になります。
///
/// 用語: このパッケージの名前です。動詞が取る目的語や補語の組を表します。
///
/// 出典: [Transitive verb, Wikipedia](https://en.wikipedia.org/wiki/Transitive_verb)
public struct VerbFrame<Head: Verb, Pattern: SentencePattern, Saturation: LacksSubject>: _VerbPhraseCore {
  public typealias _SubjectDemand = Pattern._SubjectDemand

  let pattern: Pattern

  init(_ pattern: Pattern) { self.pattern = pattern }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    _ResolvedClause(verb: Head.forms, arguments: pattern._arguments(in: environment), in: environment)
  }
}

@available(*, unavailable, message: "動詞句のままでは、主語や目的語になれません。Gerund { … } か ToInfinitive { … } にします")
extension VerbFrame: Nominal, _OrdinarySubject, SubjectPosition, _Argument where Saturation == Subjectless {
  public typealias Number = Singular
  public typealias Referent = Thing

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase { fatalError() }
}

extension Verb {
  func phrase<P: SentencePattern, State: LacksSubject>(_ pattern: P) -> VerbFrame<Self, P, State> { VerbFrame(pattern) }

  func clause<S: SubjectPosition, P: SentencePattern, PhraseState: LacksSubject, State: Saturation>(
    _ subject: S, _ pattern: P
  ) -> VerbClause<S, Self, P, PhraseState, State> {
    SubjectPredicate(finiteness: UnstatedTense(), subject: subject, predicate: VerbFrame(pattern))
  }
}

// MARK: - 第1文型 SV

extension IntransitiveVerb {
  /// She sleeps. / the man who `▢ sleeps`
  public func callAsFunction<S: _OrdinarySubject>(subject: S)
    -> VerbClause<S, Self, SV, Subjectless, S.ClauseState>
  { clause(subject, SV()) }

  /// sleep
  public func callAsFunction()
    -> VerbFrame<Self, SV, Subjectless>
  { phrase(SV()) }
}

// MARK: - 第2文型 SVC

extension LinkingVerb {
  /// She looks happy. / the man who `▢ looks happy`
  public func callAsFunction<S: _OrdinarySubject, C: AdjectivePhrase>(subject: S, complement: C)
    -> VerbClause<S, Self, SVC<C>, Subjectless, S.ClauseState>
  { clause(subject, SVC(complement: complement)) }

  /// look happy
  public func callAsFunction<C: AdjectivePhrase>(complement: C)
    -> VerbFrame<Self, SVC<C>, Subjectless>
  { phrase(SVC(complement: complement)) }
}

// 人どうしをつなぐときは、数をそろえます: They are teachers.
// 物をまとめて言うときは、そろわないこともあります: They are a team.

extension NominalLinkingVerb {
  /// They are teachers. 人が人であると言うときは、単数・複数をそろえます。
  public func callAsFunction<S: Nominal, C: NounPhrase>(subject: S, complement: C)
    -> VerbClause<S, Self, SVC<C>, Subjectless, Complete>
  where S.Referent == Person, C.Referent == Person, S.Number == C.Number { clause(subject, SVC(complement: complement)) }

  /// They are a team. 補語が物なら、数はそろわなくてもかまいません。
  public func callAsFunction<S: Nominal, C: NounPhrase>(subject: S, complement: C)
    -> VerbClause<S, Self, SVC<C>, Subjectless, Complete>
  where C.Referent == Thing { clause(subject, SVC(complement: complement)) }

  /// The problem is my friends. 主語が物なら、数はそろわなくてもかまいません。
  public func callAsFunction<S: Nominal, C: NounPhrase>(subject: S, complement: C)
    -> VerbClause<S, Self, SVC<C>, Subjectless, Complete>
  where S.Referent == Thing, C.Referent == Person { clause(subject, SVC(complement: complement)) }

  @available(*, unavailable, message: "主語の人が複数なら、補語も複数形にします: They are teachers.")
  public func callAsFunction<S: Nominal, C: NounPhrase>(subject: S, complement: C)
    -> VerbClause<S, Self, SVC<C>, Subjectless, Complete>
  where S.Referent == Person, C.Referent == Person, S.Number == Plural, C.Number == Singular { fatalError() }

  @available(*, unavailable, message: "主語の人が単数なら、補語も単数にします: She is a teacher.")
  public func callAsFunction<S: Nominal, C: NounPhrase>(subject: S, complement: C)
    -> VerbClause<S, Self, SVC<C>, Subjectless, Complete>
  where S.Referent == Person, C.Referent == Person, S.Number == Singular, C.Number == Plural { fatalError() }

  /// the men who `▢ are teachers`
  public func callAsFunction<A: Antecedent, C: NounPhrase>(subject: Gap<A>, complement: C)
    -> VerbClause<Gap<A>, Self, SVC<C>, Subjectless, MissingSubject<A>>
  where A.Number == C.Number, C.Referent == Person { clause(subject, SVC(complement: complement)) }

  /// the men who `▢ are a team`
  public func callAsFunction<A: Antecedent, C: NounPhrase>(subject: Gap<A>, complement: C)
    -> VerbClause<Gap<A>, Self, SVC<C>, Subjectless, MissingSubject<A>>
  where C.Referent == Thing { clause(subject, SVC(complement: complement)) }

  /// what `it is ▢`
  public func callAsFunction<S: Nominal, A: Antecedent>(subject: S, complement: Gap<A>)
    -> VerbClause<S, Self, SVC<Gap<A>>, SubjectlessMissingComplement<A>, MissingComplement<A>>
  { clause(subject, SVC(complement: complement)) }

  /// be a teacher。主語の人と数が合うかは、主語を付けるときに確かめます。
  public func callAsFunction<C: NounPhrase>(complement: C)
    -> VerbFrame<Self, SVC<C>, Subjectless>
  { phrase(SVC(complement: complement)) }

  /// what it `is ▢`
  public func callAsFunction<A: Antecedent>(complement: Gap<A>)
    -> VerbFrame<Self, SVC<Gap<A>>, SubjectlessMissingComplement<A>>
  { phrase(SVC(complement: complement)) }
}

extension BeVerb {
  /// The problem is to buy a gift. 名詞の働きをする準動詞も、補語になります。
  public func callAsFunction<S: _OrdinarySubject, C: VerbalPhrase & Nominal & Complement>(subject: S, complement: C)
    -> VerbClause<S, Self, SVC<C>, Subjectless, S.ClauseState>
  { clause(subject, SVC(complement: complement)) }

  /// be to buy a gift
  public func callAsFunction<C: VerbalPhrase & Nominal & Complement>(complement: C)
    -> VerbFrame<Self, SVC<C>, Subjectless>
  { phrase(SVC(complement: complement)) }

  /// The phone is on the table. 場所も be の補語のように使えます（SVA）。
  public func callAsFunction<S: _OrdinarySubject, P: PlacePhrase>(subject: S, complement: P)
    -> VerbClause<S, Self, SVA<Place<P>>, Subjectless, S.ClauseState>
  { clause(subject, SVA(phrase: Place(phrase: complement))) }

  /// be on the table
  public func callAsFunction<P: PlacePhrase>(complement: P)
    -> VerbFrame<Self, SVA<Place<P>>, Subjectless>
  { phrase(SVA(phrase: Place(phrase: complement))) }
}

// MARK: - 第2文型 SVC で、主語が形式主語

extension TakesFormalSubject {
  /// It is great to watch movies. 本当の主語を後ろに回して、形式主語の it を前に置きます。
  public func callAsFunction<A: _ActionDescription, C: VerbPhrase>(subject: FormalIt, complement: A, to realSubject: C)
    -> VerbClause<FormalIt, Self, FormalSVC<A, C>, NeedsFormalSubject, Complete>
  where C.Saturation == Subjectless { clause(subject, FormalSVC(complement: complement, realSubject: ToInfinitive(realSubject))) }

  /// be great to watch movies。主語にできるのは ``FormalIt`` だけです。
  public func callAsFunction<A: _ActionDescription, C: VerbPhrase>(complement: A, to realSubject: C)
    -> VerbFrame<Self, FormalSVC<A, C>, NeedsFormalSubject>
  where C.Saturation == Subjectless { phrase(FormalSVC(complement: complement, realSubject: ToInfinitive(realSubject))) }

  @available(*, unavailable, message: "「〜することは…だ」の主語は、形式主語の FormalIt() です: It is great to …")
  public func callAsFunction<S: NounPhrase, A: AdjectivePhrase, C: VerbPhrase>(subject: S, complement: A, to realSubject: C)
    -> VerbClause<S, Self, FormalSVC<A, C>, NeedsFormalSubject, Complete>
  { fatalError() }
}

// MARK: - 第3文型 SVO

extension TransitiveVerb {
  /// She likes music. / the man who `▢ likes music`
  public func callAsFunction<S: _OrdinarySubject, O: NounPhrase>(subject: S, object: O)
    -> VerbClause<S, Self, SVO<O>, Subjectless, S.ClauseState>
  { clause(subject, SVO(object: object)) }

  /// the music that `she likes ▢`
  public func callAsFunction<S: Nominal, A: Antecedent>(subject: S, object: Gap<A>)
    -> VerbClause<S, Self, SVO<Gap<A>>, SubjectlessMissingObject<A>, MissingObject<A>>
  { clause(subject, SVO(object: object)) }

  /// like music
  public func callAsFunction<O: NounPhrase>(object: O)
    -> VerbFrame<Self, SVO<O>, Subjectless>
  { phrase(SVO(object: object)) }

  /// a book to `read ▢`
  public func callAsFunction<A: Antecedent>(object: Gap<A>)
    -> VerbFrame<Self, SVO<Gap<A>>, SubjectlessMissingObject<A>>
  { phrase(SVO(object: object)) }

  @available(*, unavailable, message: "空いた場所は、1つの節に1つだけです")
  public func callAsFunction<A: Antecedent, B: Antecedent>(subject: Gap<A>, object: Gap<B>)
    -> VerbClause<Gap<A>, Self, SVO<Gap<B>>, SubjectlessMissingObject<B>, MissingSubject<A>>
  { fatalError() }
}

// MARK: - 第3文型 SVO で、O が動名詞や to 不定詞

extension TakesGerund {
  /// She enjoys buying gifts. / the man who `▢ enjoys buying gifts`
  public func callAsFunction<S: _OrdinarySubject, C: VerbPhrase>(subject: S, object: Gerund<C>)
    -> VerbClause<S, Self, SVO<Gerund<C>>, Subjectless, S.ClauseState>
  { clause(subject, SVO(object: object)) }

  /// enjoy buying gifts
  public func callAsFunction<C: VerbPhrase>(object: Gerund<C>)
    -> VerbFrame<Self, SVO<Gerund<C>>, Subjectless>
  { phrase(SVO(object: object)) }
}

extension TakesToInfinitive {
  /// She wants to buy a gift. / the man who `▢ wants to buy a gift`
  public func callAsFunction<S: _OrdinarySubject, C: VerbPhrase>(subject: S, object: ToInfinitive<C>)
    -> VerbClause<S, Self, SVO<ToInfinitive<C>>, Subjectless, S.ClauseState>
  { clause(subject, SVO(object: object)) }

  /// want to buy a gift
  public func callAsFunction<C: VerbPhrase>(object: ToInfinitive<C>)
    -> VerbFrame<Self, SVO<ToInfinitive<C>>, Subjectless>
  { phrase(SVO(object: object)) }
}

extension TransitiveVerb {
  @available(*, unavailable, message: "この動詞は、動名詞を目的語に取りません。取れるのは enjoy や like などです")
  public func callAsFunction<S: _OrdinarySubject, C: VerbPhrase>(subject: S, object: Gerund<C>)
    -> VerbClause<S, Self, SVO<Gerund<C>>, Subjectless, S.ClauseState>
  { fatalError() }

  @available(*, unavailable, message: "この動詞は、動名詞を目的語に取りません。取れるのは enjoy や like などです")
  public func callAsFunction<C: VerbPhrase>(object: Gerund<C>)
    -> VerbFrame<Self, SVO<Gerund<C>>, Subjectless>
  { fatalError() }

  @available(*, unavailable, message: "この動詞は、to 不定詞を目的語に取りません。取れるのは want や like などです")
  public func callAsFunction<S: _OrdinarySubject, C: VerbPhrase>(subject: S, object: ToInfinitive<C>)
    -> VerbClause<S, Self, SVO<ToInfinitive<C>>, Subjectless, S.ClauseState>
  { fatalError() }

  @available(*, unavailable, message: "この動詞は、to 不定詞を目的語に取りません。取れるのは want や like などです")
  public func callAsFunction<C: VerbPhrase>(object: ToInfinitive<C>)
    -> VerbFrame<Self, SVO<ToInfinitive<C>>, Subjectless>
  { fatalError() }
}

// MARK: - 第4文型 SVOO

extension DitransitiveVerb {
  /// She gave him a book. / the man who `▢ gave him a book`
  public func callAsFunction<S: _OrdinarySubject, I: NounPhrase, D: NounPhrase>(subject: S, indirectObject: I, directObject: D)
    -> VerbClause<S, Self, SVOO<I, D>, Subjectless, S.ClauseState>
  where D.Form: DirectObjectForm { clause(subject, SVOO(indirectObject: indirectObject, directObject: directObject)) }

  /// the book that `she gave him ▢`
  public func callAsFunction<S: Nominal, I: NounPhrase, A: Antecedent>(subject: S, indirectObject: I, directObject: Gap<A>)
    -> VerbClause<S, Self, SVOO<I, Gap<A>>, SubjectlessMissingObject<A>, MissingObject<A>>
  { clause(subject, SVOO(indirectObject: indirectObject, directObject: directObject)) }

  /// give him a book
  public func callAsFunction<I: NounPhrase, D: NounPhrase>(indirectObject: I, directObject: D)
    -> VerbFrame<Self, SVOO<I, D>, Subjectless>
  where D.Form: DirectObjectForm { phrase(SVOO(indirectObject: indirectObject, directObject: directObject)) }

  /// a book to `give him ▢`
  public func callAsFunction<I: NounPhrase, A: Antecedent>(indirectObject: I, directObject: Gap<A>)
    -> VerbFrame<Self, SVOO<I, Gap<A>>, SubjectlessMissingObject<A>>
  { phrase(SVOO(indirectObject: indirectObject, directObject: directObject)) }
}

// MARK: - 第4文型を第3文型に書き換えた形

extension GiveTypeVerb {
  /// She gave a book to him. / the man who `▢ gave a book to him`
  public func callAsFunction<S: _OrdinarySubject, O: NounPhrase, R: NounPhrase>(subject: S, object: O, to recipient: R)
    -> VerbClause<S, Self, SVOA<O, To<R>>, Subjectless, S.ClauseState>
  { clause(subject, SVOA(object: object, phrase: To(recipient))) }

  /// the book that `she gave ▢ to him`
  public func callAsFunction<S: Nominal, A: Antecedent, R: NounPhrase>(subject: S, object: Gap<A>, to recipient: R)
    -> VerbClause<S, Self, SVOA<Gap<A>, To<R>>, SubjectlessMissingObject<A>, MissingObject<A>>
  { clause(subject, SVOA(object: object, phrase: To(recipient))) }

  /// the man that `she gave a book to ▢`
  public func callAsFunction<S: Nominal, O: NounPhrase, A: Antecedent>(subject: S, object: O, to recipient: Gap<A>)
    -> VerbClause<S, Self, SVOA<O, To<Gap<A>>>, SubjectlessMissingObject<A>, MissingObject<A>>
  { clause(subject, SVOA(object: object, phrase: To(gap: recipient))) }

  /// give a book to him
  public func callAsFunction<O: NounPhrase, R: NounPhrase>(object: O, to recipient: R)
    -> VerbFrame<Self, SVOA<O, To<R>>, Subjectless>
  { phrase(SVOA(object: object, phrase: To(recipient))) }

  /// a book to `give ▢ to him`
  public func callAsFunction<A: Antecedent, R: NounPhrase>(object: Gap<A>, to recipient: R)
    -> VerbFrame<Self, SVOA<Gap<A>, To<R>>, SubjectlessMissingObject<A>>
  { phrase(SVOA(object: object, phrase: To(recipient))) }

  /// a friend to `give a book to ▢`
  public func callAsFunction<O: NounPhrase, A: Antecedent>(object: O, to recipient: Gap<A>)
    -> VerbFrame<Self, SVOA<O, To<Gap<A>>>, SubjectlessMissingObject<A>>
  { phrase(SVOA(object: object, phrase: To(gap: recipient))) }
}

// MARK: - 第5文型 SVOC

extension ComplexTransitiveVerb {
  /// She made him happy. / the woman who `▢ made him happy`
  public func callAsFunction<S: _OrdinarySubject, O: NounPhrase, C: AdjectivePhrase>(subject: S, object: O, complement: C)
    -> VerbClause<S, Self, SVOC<O, C>, Subjectless, S.ClauseState>
  { clause(subject, SVOC(object: object, complement: complement)) }

  /// the man that `she made ▢ happy`
  public func callAsFunction<S: Nominal, A: Antecedent, C: AdjectivePhrase>(subject: S, object: Gap<A>, complement: C)
    -> VerbClause<S, Self, SVOC<Gap<A>, C>, SubjectlessMissingObject<A>, MissingObject<A>>
  { clause(subject, SVOC(object: object, complement: complement)) }

  /// make him happy
  public func callAsFunction<O: NounPhrase, C: AdjectivePhrase>(object: O, complement: C)
    -> VerbFrame<Self, SVOC<O, C>, Subjectless>
  { phrase(SVOC(object: object, complement: complement)) }

  /// a man to `make ▢ happy`
  public func callAsFunction<A: Antecedent, C: AdjectivePhrase>(object: Gap<A>, complement: C)
    -> VerbFrame<Self, SVOC<Gap<A>, C>, SubjectlessMissingObject<A>>
  { phrase(SVOC(object: object, complement: complement)) }

  /// She made him a teacher. 補語が人なら、目的語と数をそろえます。
  public func callAsFunction<S: _OrdinarySubject, O: NounPhrase, C: NounPhrase>(subject: S, object: O, complement: C)
    -> VerbClause<S, Self, SVOC<O, C>, Subjectless, S.ClauseState>
  where C.Referent == Person, O.Number == C.Number { clause(subject, SVOC(object: object, complement: complement)) }

  /// the man that `she made ▢ a teacher`
  public func callAsFunction<S: Nominal, A: Antecedent, C: NounPhrase>(subject: S, object: Gap<A>, complement: C)
    -> VerbClause<S, Self, SVOC<Gap<A>, C>, SubjectlessMissingObject<A>, MissingObject<A>>
  where C.Referent == Person, A.Number == C.Number { clause(subject, SVOC(object: object, complement: complement)) }

  /// make him a teacher
  public func callAsFunction<O: NounPhrase, C: NounPhrase>(object: O, complement: C)
    -> VerbFrame<Self, SVOC<O, C>, Subjectless>
  where C.Referent == Person, O.Number == C.Number { phrase(SVOC(object: object, complement: complement)) }

  /// a man to `make ▢ a teacher`
  public func callAsFunction<A: Antecedent, C: NounPhrase>(object: Gap<A>, complement: C)
    -> VerbFrame<Self, SVOC<Gap<A>, C>, SubjectlessMissingObject<A>>
  where C.Referent == Person, A.Number == C.Number { phrase(SVOC(object: object, complement: complement)) }

  /// She made them a team.
  public func callAsFunction<S: _OrdinarySubject, O: NounPhrase, C: NounPhrase>(subject: S, object: O, complement: C)
    -> VerbClause<S, Self, SVOC<O, C>, Subjectless, S.ClauseState>
  where C.Referent == Thing { clause(subject, SVOC(object: object, complement: complement)) }

  /// the men that `she made ▢ a team`
  public func callAsFunction<S: Nominal, A: Antecedent, C: NounPhrase>(subject: S, object: Gap<A>, complement: C)
    -> VerbClause<S, Self, SVOC<Gap<A>, C>, SubjectlessMissingObject<A>, MissingObject<A>>
  where C.Referent == Thing { clause(subject, SVOC(object: object, complement: complement)) }

  /// make them a team
  public func callAsFunction<O: NounPhrase, C: NounPhrase>(object: O, complement: C)
    -> VerbFrame<Self, SVOC<O, C>, Subjectless>
  where C.Referent == Thing { phrase(SVOC(object: object, complement: complement)) }

  /// men to `make ▢ a team`
  public func callAsFunction<A: Antecedent, C: NounPhrase>(object: Gap<A>, complement: C)
    -> VerbFrame<Self, SVOC<Gap<A>, C>, SubjectlessMissingObject<A>>
  where C.Referent == Thing { phrase(SVOC(object: object, complement: complement)) }
}

// 目的語が動名詞のとき
extension ComplexTransitiveVerb {
  /// She made buying gifts stressful.
  public func callAsFunction<S: _OrdinarySubject, O: VerbPhrase, C: AdjectivePhrase>(subject: S, object: Gerund<O>, complement: C)
    -> VerbClause<S, Self, SVOC<Gerund<O>, C>, Subjectless, S.ClauseState>
  { clause(subject, SVOC(object: object, complement: complement)) }

  /// make buying gifts stressful
  public func callAsFunction<O: VerbPhrase, C: AdjectivePhrase>(object: Gerund<O>, complement: C)
    -> VerbFrame<Self, SVOC<Gerund<O>, C>, Subjectless>
  { phrase(SVOC(object: object, complement: complement)) }

  /// She called buying gifts a problem.
  public func callAsFunction<S: _OrdinarySubject, O: VerbPhrase, C: NounPhrase>(subject: S, object: Gerund<O>, complement: C)
    -> VerbClause<S, Self, SVOC<Gerund<O>, C>, Subjectless, S.ClauseState>
  where C.Referent == Thing { clause(subject, SVOC(object: object, complement: complement)) }

  /// call buying gifts a problem
  public func callAsFunction<O: VerbPhrase, C: NounPhrase>(object: Gerund<O>, complement: C)
    -> VerbFrame<Self, SVOC<Gerund<O>, C>, Subjectless>
  where C.Referent == Thing { phrase(SVOC(object: object, complement: complement)) }
}

// MARK: - 第5文型 SVOC で、C が動詞の原形

extension TakesBareInfinitive {
  /// She watched him open the box. / the woman who `▢ watched him open the box`
  public func callAsFunction<S: _OrdinarySubject, O: NounPhrase, C: VerbPhrase>(subject: S, object: O, complement: C)
    -> VerbClause<S, Self, SVOC<O, BareInfinitive<C>>, Subjectless, S.ClauseState>
  where C.Saturation == Subjectless, C.Aspect == SimpleAspect { clause(subject, SVOC(object: object, complement: BareInfinitive(content: complement))) }

  /// the man that `she watched ▢ open the box`
  public func callAsFunction<S: Nominal, A: Antecedent, C: VerbPhrase>(subject: S, object: Gap<A>, complement: C)
    -> VerbClause<S, Self, SVOC<Gap<A>, BareInfinitive<C>>, SubjectlessMissingObject<A>, MissingObject<A>>
  where C.Saturation == Subjectless, C.Aspect == SimpleAspect { clause(subject, SVOC(object: object, complement: BareInfinitive(content: complement))) }

  /// watch him open the box
  public func callAsFunction<O: NounPhrase, C: VerbPhrase>(object: O, complement: C)
    -> VerbFrame<Self, SVOC<O, BareInfinitive<C>>, Subjectless>
  where C.Saturation == Subjectless, C.Aspect == SimpleAspect { phrase(SVOC(object: object, complement: BareInfinitive(content: complement))) }

  /// someone to `watch ▢ open the box`
  public func callAsFunction<A: Antecedent, C: VerbPhrase>(object: Gap<A>, complement: C)
    -> VerbFrame<Self, SVOC<Gap<A>, BareInfinitive<C>>, SubjectlessMissingObject<A>>
  where C.Saturation == Subjectless, C.Aspect == SimpleAspect { phrase(SVOC(object: object, complement: BareInfinitive(content: complement))) }

  @available(*, unavailable, message: "知覚動詞や使役動詞の補語は、完了形にしません: watch him open it")
  public func callAsFunction<S: _OrdinarySubject, O: _Argument, C: VerbPhrase>(subject: S, object: O, complement: C)
    -> VerbClause<S, Self, SVOC<O, BareInfinitive<C>>, Subjectless, S.ClauseState>
  where C.Saturation == Subjectless, C.Aspect: _IsPerfect { fatalError() }

  @available(*, unavailable, message: "知覚動詞や使役動詞の補語は、完了形にしません: watch him open it")
  public func callAsFunction<O: _Argument, C: VerbPhrase>(object: O, complement: C)
    -> VerbFrame<Self, SVOC<O, BareInfinitive<C>>, Subjectless>
  where C.Saturation == Subjectless, C.Aspect: _IsPerfect { fatalError() }
}

// MARK: - 決まった前置詞で相手を取る

extension TakesObjectWithTo {
  /// She listens to music. / the man who `▢ listens to music`
  public func callAsFunction<S: _OrdinarySubject, O: PrepositionObject>(subject: S, to object: O)
    -> VerbClause<S, Self, SVA<To<O>>, Subjectless, S.ClauseState>
  { clause(subject, SVA(phrase: To(object))) }

  /// the music that `she listens to ▢`
  public func callAsFunction<S: Nominal, A: Antecedent>(subject: S, to object: Gap<A>)
    -> VerbClause<S, Self, SVA<To<Gap<A>>>, SubjectlessMissingObject<A>, MissingObject<A>>
  { clause(subject, SVA(phrase: To(gap: object))) }

  /// listen to music
  public func callAsFunction<O: PrepositionObject>(to object: O)
    -> VerbFrame<Self, SVA<To<O>>, Subjectless>
  { phrase(SVA(phrase: To(object))) }

  /// music to `listen to ▢`
  public func callAsFunction<A: Antecedent>(to object: Gap<A>)
    -> VerbFrame<Self, SVA<To<Gap<A>>>, SubjectlessMissingObject<A>>
  { phrase(SVA(phrase: To(gap: object))) }
}

extension TakesObjectWithFor {
  /// She waited for him. / the man who `▢ waited for her`
  public func callAsFunction<S: _OrdinarySubject, O: PrepositionObject>(subject: S, for object: O)
    -> VerbClause<S, Self, SVA<For<O>>, Subjectless, S.ClauseState>
  { clause(subject, SVA(phrase: For(object))) }

  /// the man that `she waited for ▢`
  public func callAsFunction<S: Nominal, A: Antecedent>(subject: S, for object: Gap<A>)
    -> VerbClause<S, Self, SVA<For<Gap<A>>>, SubjectlessMissingObject<A>, MissingObject<A>>
  { clause(subject, SVA(phrase: For(gap: object))) }

  /// wait for him
  public func callAsFunction<O: PrepositionObject>(for object: O)
    -> VerbFrame<Self, SVA<For<O>>, Subjectless>
  { phrase(SVA(phrase: For(object))) }

  /// a friend to `wait for ▢`
  public func callAsFunction<A: Antecedent>(for object: Gap<A>)
    -> VerbFrame<Self, SVA<For<Gap<A>>>, SubjectlessMissingObject<A>>
  { phrase(SVA(phrase: For(gap: object))) }
}

extension TakesObjectWithAt {
  /// She looked at him. / the man who `▢ looked at her`
  public func callAsFunction<S: _OrdinarySubject, O: PrepositionObject>(subject: S, at object: O)
    -> VerbClause<S, Self, SVA<At<O>>, Subjectless, S.ClauseState>
  { clause(subject, SVA(phrase: At(object))) }

  /// the man that `she looked at ▢`
  public func callAsFunction<S: Nominal, A: Antecedent>(subject: S, at object: Gap<A>)
    -> VerbClause<S, Self, SVA<At<Gap<A>>>, SubjectlessMissingObject<A>, MissingObject<A>>
  { clause(subject, SVA(phrase: At(gap: object))) }

  /// look at him
  public func callAsFunction<O: PrepositionObject>(at object: O)
    -> VerbFrame<Self, SVA<At<O>>, Subjectless>
  { phrase(SVA(phrase: At(object))) }

  /// a phone to `look at ▢`
  public func callAsFunction<A: Antecedent>(at object: Gap<A>)
    -> VerbFrame<Self, SVA<At<Gap<A>>>, SubjectlessMissingObject<A>>
  { phrase(SVA(phrase: At(gap: object))) }
}

// MARK: - 場所も必要

extension PlacementVerb {
  /// She put the phone on the table. / the man who `▢ put the phone on the table`
  public func callAsFunction<S: _OrdinarySubject, O: NounPhrase, P: PlacePhrase>(subject: S, object: O, place: P)
    -> VerbClause<S, Self, SVOA<O, Place<P>>, Subjectless, S.ClauseState>
  { clause(subject, SVOA(object: object, phrase: Place(phrase: place))) }

  /// the phone that `she put ▢ on the table`
  public func callAsFunction<S: Nominal, A: Antecedent, P: PlacePhrase>(subject: S, object: Gap<A>, place: P)
    -> VerbClause<S, Self, SVOA<Gap<A>, Place<P>>, SubjectlessMissingObject<A>, MissingObject<A>>
  { clause(subject, SVOA(object: object, phrase: Place(phrase: place))) }

  /// put the phone on the table
  public func callAsFunction<O: NounPhrase, P: PlacePhrase>(object: O, place: P)
    -> VerbFrame<Self, SVOA<O, Place<P>>, Subjectless>
  { phrase(SVOA(object: object, phrase: Place(phrase: place))) }

  /// a phone to `put ▢ on the table`
  public func callAsFunction<A: Antecedent, P: PlacePhrase>(object: Gap<A>, place: P)
    -> VerbFrame<Self, SVOA<Gap<A>, Place<P>>, SubjectlessMissingObject<A>>
  { phrase(SVOA(object: object, phrase: Place(phrase: place))) }
}
