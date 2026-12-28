// 前置詞句。名詞に付ければ名詞に、節に付ければ動詞にかかります。
//
//     See(subject: I(), object: Man().the()).in(Room().the())   // 部屋で見た
//     See(subject: I(), object: Man().the().in(Room().the()))   // 部屋にいる男を見た
//
// 型では、ModifiedNoun<…, On<…>> と ModifiedVerb<…, On<…>> の違いになります。

/// 前置詞。名詞句や動名詞の前に置き、前置詞句を作る語です。
///
/// 後ろの代名詞は目的格になります（with him）。後ろに動詞を続けるときは、動名詞にします（about buying）。
///
/// - 正: `on the table`
/// - 誤: `on table` → 可算名詞の単数に限定詞がない
public protocol Preposition: Word {
  static var text: String { get }
}

/// 場所を表せる前置詞: on, in, at
public protocol PlacePreposition: Preposition {}

/// 本来の目的で行く場所の前で、冠詞が要らない前置詞: at, to, from
///
/// in school や after school とも言いますが、いま書けるのはこの3つだけです。
///
/// - 正: `go to school`
public protocol TakesActivityPlace: Preposition {}

/// 前置詞句。前置詞と、その目的語のまとまりです: on the table
///
/// 名詞にかかれば形容詞の働き、動詞にかかれば副詞の働きをします。同じ句でも、付けた所で意味が変わります。
///
/// ```swift
/// See(subject: I(), object: Man().the().in(Room().the()))   // 部屋にいる男を見た（形容詞の働き）
/// See(subject: I(), object: Man().the()).in(Room().the())   // 部屋で、男を見た（副詞の働き）
/// ```
public struct PrepositionalPhrase<P: Preposition, Object: _Argument>: Phrase, Adjectival, Adverbial, _RequiredPhrase {
  let object: Object

  public init(_ object: Object) where Object: PrepositionObject { self.object = object }
  /// 本来の目的で行く場所には、冠詞が要りません: at school
  public init(_ place: Object) where Object: ActivityPlaceNoun, P: TakesActivityPlace { object = place }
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
public protocol PlacePhrase: Phrase, _RequiredPhrase {}

extension PrepositionalPhrase: PlacePhrase where P: PlacePreposition {}

// MARK: - 名詞にかかる

extension NounHeaded where Form: DescribableForm {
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

// MARK: - 動詞にかかる

extension VerbHeaded {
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

  /// work at school
  public func at<N: ActivityPlaceNoun>(_ place: N) -> ModifiedVerb<Self, At<N>> { modified(At(place)) }
  /// come from school
  public func from<N: ActivityPlaceNoun>(_ place: N) -> ModifiedVerb<Self, From<N>> { modified(From(place)) }
}

extension VerbHeaded where Head: TakesTo {
  /// 行き先か話し相手: went to the city / talked to him
  public func to<N: PrepositionObject>(_ object: N) -> ModifiedVerb<Self, To<N>> {
    modified(To(object))
  }

  /// go to school
  public func to<N: ActivityPlaceNoun>(_ place: N) -> ModifiedVerb<Self, To<N>> { modified(To(place)) }
}

extension VerbHeaded where Head: TakesAbout {
  /// 話題: talked about the movie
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
public struct StrandedPreposition<Content: VerbHeaded, P: Preposition, Missing: Antecedent>: _PrimitiveVerbHeaded {
  public typealias Aspect = Content.Aspect
  public typealias Polarity = Content.Polarity
  public typealias Head = Content.Head
  public typealias Saturation = MissingPrepositionObject<Content.Saturation, Missing>

  let content: Content
  let phrase: PrepositionalPhrase<P, Gap<Missing>>

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var clause = content._resolve(in: environment)
    phrase._attach(to: &clause, in: environment)
    return clause
  }
}

extension StrandedPreposition: Clause where Content.Saturation: HasSubject {}

extension VerbHeaded where Saturation: CanStrandPreposition {
  func stranded<P: Preposition, A: Antecedent>(_: P.Type, _ gap: Gap<A>) -> StrandedPreposition<Self, P, A> {
    StrandedPreposition(content: self, phrase: PrepositionalPhrase(gap: gap))
  }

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

extension VerbHeaded where Saturation: CanStrandPreposition, Head: TakesTo {
  public func to<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, ToPreposition, A> {
    stranded(ToPreposition.self, gap)
  }
}

extension VerbHeaded where Saturation: CanStrandPreposition, Head: TakesAbout {
  public func about<A: Antecedent>(_ gap: Gap<A>) -> StrandedPreposition<Self, AboutPreposition, A> {
    stranded(AboutPreposition.self, gap)
  }
}
