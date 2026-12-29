// 前置詞句。名詞に付ければ名詞に、節に付ければ動詞にかかります。
//
//     I { See { Man().the() } }.in(Room().the())   // 部屋で見た
//     I { See { Man().the().in(Room().the()) } }   // 部屋にいる男を見た
//
// 型では、ModifiedNoun<…, On<…>> と ModifiedVerb<…, On<…>> の違いになります。

/// 前置詞。名詞句や動名詞の前に置き、前置詞句を作る語です。
///
/// 後ろの代名詞は目的格になります（with him）。後ろに動詞を続けるときは、動名詞にします（about buying）。
///
/// - 正: `on the table`
/// - 誤: `on table` → 可算名詞の単数に限定詞がない
///
/// 用語: preposition（前置詞）。文法の用語です。
///
/// 出典: [Preposition and postposition, Wikipedia](https://en.wikipedia.org/wiki/Preposition_and_postposition)
public protocol Preposition: Word {
  static var text: String { get }
}

/// 場所を表せる前置詞: on, in, at
///
/// 用語: このパッケージの名前です。場所を表す前置詞と、その句です。
///
/// 出典: [Preposition and postposition, Wikipedia](https://en.wikipedia.org/wiki/Preposition_and_postposition)
public protocol PlacePreposition: Preposition {}

/// 本来の目的で行く場所の前で、冠詞が要らない前置詞: at, to, from
///
/// in school や after school とも言いますが、いま書けるのはこの3つだけです。
///
/// - 正: `go to school`
///
/// 用語: このパッケージの名前です。go to school のように、本来の目的で行くとき冠詞が付かない、という規則をもとにしています。
///
/// 出典: [Articles: 'the' or no article, British Council](https://learnenglish.britishcouncil.org/beginner-grammar/articles-2)
public protocol TakesActivityPlace: Preposition {}

/// 前置詞句。前置詞と、その目的語のまとまりです: on the table
///
/// 名詞にかかれば形容詞の働き、動詞にかかれば副詞の働きをします。同じ句でも、付けた所で意味が変わります。
///
/// ```swift
/// I { See { Man().the().in(Room().the()) } }   // 部屋にいる男を見た（形容詞の働き）
/// I { See { Man().the() } }.in(Room().the())   // 部屋で、男を見た（副詞の働き）
/// ```
///
/// 用語: prepositional phrase（前置詞句）。文法の用語です。
///
/// 出典: [Preposition and postposition, Wikipedia](https://en.wikipedia.org/wiki/Preposition_and_postposition)
public struct PrepositionalPhrase<P: Preposition, Object: _Argument>: Phrase, Adjectival, Adverbial, _RequiredPhrase {
  let object: Object

  public init(_ object: Object) where Object: PrepositionObject { self.object = object }
  /// 本来の目的で行く場所には、冠詞が要りません: at school
  public init(_ place: Object) where Object: ActivityPlaceNoun, P: TakesActivityPlace { object = place }
  /// 目的語を中に書く形です: `On { The { Table() } }`
  public init(_ object: () -> Object) where Object: PrepositionObject { self.object = object() }
  /// 本来の目的で行く場所: `At { School() }`
  public init(_ place: () -> Object) where Object: ActivityPlaceNoun, P: TakesActivityPlace { object = place() }
  /// 目的語が空いた形: the music that she listens `to ▢`。動詞の `{ }` の中に書きます: `Listen { To { music } }`
  public init<A: Antecedent>(_ gap: () -> Object) where Object == Gap<A> { object = gap() }
  init(gap: Object) { object = gap }

  public func _resolveRequired(in environment: _GrammarEnvironment) -> _ResolvedRequiredPhrase {
    _ResolvedRequiredPhrase(phrase: resolvePhrase(in: environment), role: .prepositionalPhrase)
  }

  func resolvePhrase(in environment: _GrammarEnvironment) -> ResolvedPrepositionalPhrase {
    ResolvedPrepositionalPhrase(preposition: P.text, object: object._resolveArgument(.objective, in: environment))
  }

  public func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment) {
    phrase.prepositionalPhrases.append(resolvePhrase(in: environment))
  }

  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.prepositionalPhrase(resolvePhrase(in: environment)))
  }
}

/// 場所を表す前置詞句。be の補語の位置や、put に必要な場所に使います。
///
/// - 正: `The phone is on the table.` / `She put it on the table.`
/// - 誤: `She put it.` → 場所がない
///
/// 用語: このパッケージの名前です。場所を表す前置詞と、その句です。
///
/// 出典: [Preposition and postposition, Wikipedia](https://en.wikipedia.org/wiki/Preposition_and_postposition)
public protocol PlacePhrase: Phrase, _RequiredPhrase {}

extension PrepositionalPhrase: PlacePhrase where P: PlacePreposition {}

// MARK: - 名詞にかかる

extension NounHeaded where Form: TakesPrepositionalPhrase {
  public func on<N: PrepositionObject>(_ object: N) -> ModifiedNoun<Self, On<N>> {
    modified(On(object))
  }

  public func `in`<N: PrepositionObject>(_ object: N) -> ModifiedNoun<Self, In<N>> {
    modified(In(object))
  }

  public func at<N: PrepositionObject>(_ object: N) -> ModifiedNoun<Self, At<N>> {
    modified(At(object))
  }

  public func from<N: PrepositionObject>(_ object: N) -> ModifiedNoun<Self, From<N>> {
    modified(From(object))
  }

  public func with<N: PrepositionObject>(_ object: N) -> ModifiedNoun<Self, With<N>> {
    modified(With(object))
  }

  public func about<N: PrepositionObject>(_ object: N) -> ModifiedNoun<Self, About<N>> {
    modified(About(object))
  }
}

// 限定詞が付いたあとでも、限定詞の内側に入ります: the [phone on the table]
extension DeterminedNoun {
  public func on<N: PrepositionObject>(_ object: N) -> DeterminedNoun<ModifiedNoun<Content, On<N>>, D> {
    inserting(On(object))
  }

  public func `in`<N: PrepositionObject>(_ object: N) -> DeterminedNoun<ModifiedNoun<Content, In<N>>, D> {
    inserting(In(object))
  }

  public func at<N: PrepositionObject>(_ object: N) -> DeterminedNoun<ModifiedNoun<Content, At<N>>, D> {
    inserting(At(object))
  }

  public func from<N: PrepositionObject>(_ object: N) -> DeterminedNoun<ModifiedNoun<Content, From<N>>, D> {
    inserting(From(object))
  }

  public func with<N: PrepositionObject>(_ object: N) -> DeterminedNoun<ModifiedNoun<Content, With<N>>, D> {
    inserting(With(object))
  }

  public func about<N: PrepositionObject>(_ object: N) -> DeterminedNoun<ModifiedNoun<Content, About<N>>, D> {
    inserting(About(object))
  }
}

// MARK: - 動詞にかかる

extension VerbHeaded {
  public func on<N: PrepositionObject>(_ object: N) -> Modified<On<N>> {
    modified(On(object))
  }

  public func `in`<N: PrepositionObject>(_ object: N) -> Modified<In<N>> {
    modified(In(object))
  }

  public func at<N: PrepositionObject>(_ object: N) -> Modified<At<N>> {
    modified(At(object))
  }

  public func from<N: PrepositionObject>(_ object: N) -> Modified<From<N>> {
    modified(From(object))
  }

  public func with<N: PrepositionObject>(_ object: N) -> Modified<With<N>> {
    modified(With(object))
  }

  public func `for`<N: PrepositionObject>(_ object: N) -> Modified<For<N>> {
    modified(For(object))
  }

  /// work at school
  public func at<N: ActivityPlaceNoun>(_ place: N) -> Modified<At<N>> { modified(At(place)) }
  /// come from school
  public func from<N: ActivityPlaceNoun>(_ place: N) -> Modified<From<N>> { modified(From(place)) }
}

extension VerbHeaded where Head: TakesTo {
  /// 行き先か話し相手: went to the city / talked to him
  public func to<N: PrepositionObject>(_ object: N) -> Modified<To<N>> {
    modified(To(object))
  }

  /// go to school
  public func to<N: ActivityPlaceNoun>(_ place: N) -> Modified<To<N>> { modified(To(place)) }
}

extension VerbHeaded where Head: TakesAbout {
  /// 話題: talked about the movie
  public func about<N: PrepositionObject>(_ object: N) -> Modified<About<N>> {
    modified(About(object))
  }
}

// The same on a verb phrase, where the type can stay short.
extension _VerbPhraseCore {
  public func on<N: PrepositionObject>(_ object: N) -> ModifiedVerb<Self, On<N>> {
    modified(On(object))
  }

  public func `in`<N: PrepositionObject>(_ object: N) -> ModifiedVerb<Self, In<N>> {
    modified(In(object))
  }

  public func at<N: PrepositionObject>(_ object: N) -> ModifiedVerb<Self, At<N>> {
    modified(At(object))
  }

  public func from<N: PrepositionObject>(_ object: N) -> ModifiedVerb<Self, From<N>> {
    modified(From(object))
  }

  public func with<N: PrepositionObject>(_ object: N) -> ModifiedVerb<Self, With<N>> {
    modified(With(object))
  }

  public func `for`<N: PrepositionObject>(_ object: N) -> ModifiedVerb<Self, For<N>> {
    modified(For(object))
  }

  public func at<N: ActivityPlaceNoun>(_ place: N) -> ModifiedVerb<Self, At<N>> { modified(At(place)) }
  public func from<N: ActivityPlaceNoun>(_ place: N) -> ModifiedVerb<Self, From<N>> { modified(From(place)) }
}

extension _VerbPhraseCore where Head: TakesTo {
  public func to<N: PrepositionObject>(_ object: N) -> ModifiedVerb<Self, To<N>> {
    modified(To(object))
  }

  public func to<N: ActivityPlaceNoun>(_ place: N) -> ModifiedVerb<Self, To<N>> { modified(To(place)) }
}

extension _VerbPhraseCore where Head: TakesAbout {
  public func about<N: PrepositionObject>(_ object: N) -> ModifiedVerb<Self, About<N>> {
    modified(About(object))
  }
}

// MARK: - 目的語が空いた前置詞句

/// 前置詞だけが後ろに残った形: the table that `he left the phone on ▢`
///
/// 関係代名詞や疑問詞、to 不定詞の前の名詞が、前置詞の目的語にあたるときの形です。
///
/// - 正: `What does she talk about?` / `music to listen to`
/// - 誤: `What does she talk about it?`
///
/// 用語: stranded preposition（前置詞残留）。文法の用語です。preposition stranding という用語は、1964年に作られたとされます。
///
/// 出典: [Preposition stranding, Wikipedia](https://en.wikipedia.org/wiki/Preposition_stranding)
public struct StrandedPreposition<Content: _VerbPhraseCore, P: Preposition, Missing: Antecedent>: _VerbPhraseCore
where Content.Saturation == Subjectless {
  public typealias Head = Content.Head
  public typealias Saturation = MissingPrepositionObject<Subjectless, Missing>
  public typealias _SubjectDemand = Content._SubjectDemand

  let content: Content
  let phrase: PrepositionalPhrase<P, Gap<Missing>>

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var clause = content._resolve(in: environment)
    phrase._attach(to: &clause, in: environment)
    return clause
  }
}

extension _VerbPhraseCore where Saturation == Subjectless {
  func stranded<P: Preposition, A: Antecedent>(_: P.Type, _ gap: Gap<A>) -> StrandedPreposition<Self, P, A> {
    StrandedPreposition(content: self, phrase: PrepositionalPhrase(gap: gap))
  }
}

extension VerbHeaded where Predicate.Saturation == Subjectless {
  /// 前置詞の目的語が空いた節。
  public typealias Stranding<P: Preposition, A: Antecedent> = SubjectPredicate<
    Finiteness, Subject, StrandedPreposition<Predicate, P, A>, Polarity, Aspect, MissingPrepositionObject<Complete, A>
  >
  /// 前置詞の目的語が空いた、否定や完了形の動詞句。
  public typealias StrandingPhrase<P: Preposition, A: Antecedent> = SubjectPredicate<
    Finiteness, Subject, StrandedPreposition<Predicate, P, A>, Polarity, Aspect, MissingPrepositionObject<Subjectless, A>
  >

  func stranded<P: Preposition, A: Antecedent, State>(
    _: P.Type, _ gap: Gap<A>
  ) -> SubjectPredicate<Finiteness, Subject, StrandedPreposition<Predicate, P, A>, Polarity, Aspect, State> {
    let structure = _structure
    return SubjectPredicate(
      finiteness: structure.finiteness, subject: structure.subject,
      predicate: structure.predicate.stranded(P.self, gap))
  }
}

extension Clause where Saturation == Complete, Predicate.Saturation == Subjectless {
  public func on<A: Antecedent>(_ gap: Gap<A>) -> Stranding<OnPreposition, A> {
    stranded(OnPreposition.self, gap)
  }
  public func `in`<A: Antecedent>(_ gap: Gap<A>) -> Stranding<InPreposition, A> {
    stranded(InPreposition.self, gap)
  }
  public func at<A: Antecedent>(_ gap: Gap<A>) -> Stranding<AtPreposition, A> {
    stranded(AtPreposition.self, gap)
  }
  public func from<A: Antecedent>(_ gap: Gap<A>) -> Stranding<FromPreposition, A> {
    stranded(FromPreposition.self, gap)
  }
  public func with<A: Antecedent>(_ gap: Gap<A>) -> Stranding<WithPreposition, A> {
    stranded(WithPreposition.self, gap)
  }
  public func `for`<A: Antecedent>(_ gap: Gap<A>) -> Stranding<ForPreposition, A> {
    stranded(ForPreposition.self, gap)
  }
}

extension Clause where Saturation == Complete, Predicate.Saturation == Subjectless, Head: TakesTo {
  public func to<A: Antecedent>(_ gap: Gap<A>) -> Stranding<ToPreposition, A> {
    stranded(ToPreposition.self, gap)
  }
}

extension Clause where Saturation == Complete, Predicate.Saturation == Subjectless, Head: TakesAbout {
  public func about<A: Antecedent>(_ gap: Gap<A>) -> Stranding<AboutPreposition, A> {
    stranded(AboutPreposition.self, gap)
  }
}

extension _VerbPhraseCore where Saturation == Subjectless {
  public func on<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, OnPreposition, A> {
    stranded(OnPreposition.self, gap)
  }
  public func `in`<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, InPreposition, A> {
    stranded(InPreposition.self, gap)
  }
  public func at<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, AtPreposition, A> {
    stranded(AtPreposition.self, gap)
  }
  public func from<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, FromPreposition, A> {
    stranded(FromPreposition.self, gap)
  }
  public func with<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, WithPreposition, A> {
    stranded(WithPreposition.self, gap)
  }
  public func `for`<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, ForPreposition, A> {
    stranded(ForPreposition.self, gap)
  }
}

extension _VerbPhraseCore where Saturation == Subjectless, Head: TakesTo {
  public func to<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, ToPreposition, A> {
    stranded(ToPreposition.self, gap)
  }
}

extension _VerbPhraseCore where Saturation == Subjectless, Head: TakesAbout {
  public func about<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, AboutPreposition, A> {
    stranded(AboutPreposition.self, gap)
  }
}

extension VerbPhrase where Saturation == Subjectless, Predicate.Saturation == Subjectless {
  public func on<A: Antecedent>(_ gap: Gap<A>) -> StrandingPhrase<OnPreposition, A> {
    stranded(OnPreposition.self, gap)
  }
  public func `in`<A: Antecedent>(_ gap: Gap<A>) -> StrandingPhrase<InPreposition, A> {
    stranded(InPreposition.self, gap)
  }
  public func at<A: Antecedent>(_ gap: Gap<A>) -> StrandingPhrase<AtPreposition, A> {
    stranded(AtPreposition.self, gap)
  }
  public func from<A: Antecedent>(_ gap: Gap<A>) -> StrandingPhrase<FromPreposition, A> {
    stranded(FromPreposition.self, gap)
  }
  public func with<A: Antecedent>(_ gap: Gap<A>) -> StrandingPhrase<WithPreposition, A> {
    stranded(WithPreposition.self, gap)
  }
  public func `for`<A: Antecedent>(_ gap: Gap<A>) -> StrandingPhrase<ForPreposition, A> {
    stranded(ForPreposition.self, gap)
  }
}

extension VerbPhrase where Saturation == Subjectless, Predicate.Saturation == Subjectless, Head: TakesTo {
  public func to<A: Antecedent>(_ gap: Gap<A>) -> StrandingPhrase<ToPreposition, A> {
    stranded(ToPreposition.self, gap)
  }
}

extension VerbPhrase where Saturation == Subjectless, Predicate.Saturation == Subjectless, Head: TakesAbout {
  public func about<A: Antecedent>(_ gap: Gap<A>) -> StrandingPhrase<AboutPreposition, A> {
    stranded(AboutPreposition.self, gap)
  }
}

extension VerbHeaded where Saturation == Asked {
  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public func on<A: Antecedent>(_ gap: Gap<A>) -> Stranding<OnPreposition, A> { fatalError() }
  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public func `in`<A: Antecedent>(_ gap: Gap<A>) -> Stranding<OnPreposition, A> { fatalError() }
  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public func at<A: Antecedent>(_ gap: Gap<A>) -> Stranding<OnPreposition, A> { fatalError() }
  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public func from<A: Antecedent>(_ gap: Gap<A>) -> Stranding<OnPreposition, A> { fatalError() }
  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public func with<A: Antecedent>(_ gap: Gap<A>) -> Stranding<OnPreposition, A> { fatalError() }
  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public func `for`<A: Antecedent>(_ gap: Gap<A>) -> Stranding<OnPreposition, A> { fatalError() }
  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public func to<A: Antecedent>(_ gap: Gap<A>) -> Stranding<OnPreposition, A> { fatalError() }
  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public func about<A: Antecedent>(_ gap: Gap<A>) -> Stranding<OnPreposition, A> { fatalError() }
}
