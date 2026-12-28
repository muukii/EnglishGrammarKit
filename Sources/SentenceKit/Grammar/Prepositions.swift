// 前置詞句。名詞に付ければ名詞に、節に付ければ動詞にかかります。
//
//     See(subject: I(), object: Man().the()).in(Room().the())   // 部屋で見た
//     See(subject: I(), object: Man().the().in(Room().the()))   // 部屋にいる男を見た
//
// 型でも、On<…> などがどちらに付いているかが見分けられます。

/// 前置詞句。前置詞と、その目的語です: on the table
///
/// 名詞にかかれば形容詞の働き、動詞にかかれば副詞の働きをします。後ろの代名詞は目的格になります（with him）。
///
/// - 正: `on the table`
/// - 誤: `on table` → 可算名詞の単数に限定詞がない
public protocol PrepositionalPhrase: NounModifier, ClauseModifier, RequiredPhrase {
  associatedtype Object: Argument
  static var _word: String { get }
  var _object: Object { get }
}

extension PrepositionalPhrase {
  public func _resolveRequired(in environment: _GrammarEnvironment) -> _ResolvedRequiredPhrase {
    _ResolvedRequiredPhrase(phrase: _resolvePhrase(in: environment), role: .prepositionalPhrase)
  }

  func _resolvePhrase(in environment: _GrammarEnvironment) -> ResolvedPrepositionalPhrase {
    ResolvedPrepositionalPhrase(
      preposition: Self._word, object: _object._resolveArgument(.objective, in: environment))
  }

  public func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment) {
    phrase.prepositionalPhrases.append(_resolvePhrase(in: environment))
  }

  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.prepositionalPhrase(_resolvePhrase(in: environment)))
  }
}

/// 場所を表す前置詞句。be の補語の位置や、put に必要な場所に使います。
///
/// - 正: `The phone is on the table.` / `She put it on the table.`
/// - 誤: `She put it.` → 場所がない
public protocol PlacePhrase: PrepositionalPhrase {}

// MARK: - 前置詞

/// on the table
public struct On<Object: Argument>: PlacePhrase {
  public static var _word: String { "on" }
  public let _object: Object

  public init(_ object: Object) where Object: NounPhrase, Object.Form: ArgumentForm { _object = object }
  init(gap: Object) { _object = gap }
}

/// in the room
public struct In<Object: Argument>: PlacePhrase {
  public static var _word: String { "in" }
  public let _object: Object

  public init(_ object: Object) where Object: NounPhrase, Object.Form: ArgumentForm { _object = object }
  init(gap: Object) { _object = gap }
}

/// at the city / at school
public struct At<Object: Argument>: PlacePhrase {
  public static var _word: String { "at" }
  public let _object: Object

  public init(_ object: Object) where Object: NounPhrase, Object.Form: ArgumentForm { _object = object }
  /// 本来の目的で行く場所には、冠詞が要りません。
  public init(_ place: Object) where Object: ActivityPlaceNoun { _object = place }
  init(gap: Object) { _object = gap }
}

/// to the city / to school
public struct To<Object: Argument>: PrepositionalPhrase {
  public static var _word: String { "to" }
  public let _object: Object

  public init(_ object: Object) where Object: NounPhrase, Object.Form: ArgumentForm { _object = object }
  /// 本来の目的で行く場所には、冠詞が要りません。
  public init(_ place: Object) where Object: ActivityPlaceNoun { _object = place }
  init(gap: Object) { _object = gap }
}

/// from the city / from school
public struct From<Object: Argument>: PrepositionalPhrase {
  public static var _word: String { "from" }
  public let _object: Object

  public init(_ object: Object) where Object: NounPhrase, Object.Form: ArgumentForm { _object = object }
  /// 本来の目的で行く場所には、冠詞が要りません。
  public init(_ place: Object) where Object: ActivityPlaceNoun { _object = place }
  init(gap: Object) { _object = gap }
}

/// with him
public struct With<Object: Argument>: PrepositionalPhrase {
  public static var _word: String { "with" }
  public let _object: Object

  public init(_ object: Object) where Object: NounPhrase, Object.Form: ArgumentForm { _object = object }
  init(gap: Object) { _object = gap }
}

/// for him
public struct For<Object: Argument>: PrepositionalPhrase {
  public static var _word: String { "for" }
  public let _object: Object

  public init(_ object: Object) where Object: NounPhrase, Object.Form: ArgumentForm { _object = object }
  init(gap: Object) { _object = gap }
}

/// about the movie
public struct About<Object: Argument>: PrepositionalPhrase {
  public static var _word: String { "about" }
  public let _object: Object

  public init(_ object: Object) where Object: NounPhrase, Object.Form: ArgumentForm { _object = object }
  init(gap: Object) { _object = gap }
}

// MARK: - 名詞にかかる

extension NounPhrase where Form: DescribableForm {
  public func on<N: NounPhrase>(_ object: N) -> ModifiedNoun<Self, On<N>>
  where N.Form: ArgumentForm { modified(On(object)) }

  public func `in`<N: NounPhrase>(_ object: N) -> ModifiedNoun<Self, In<N>>
  where N.Form: ArgumentForm { modified(In(object)) }

  public func at<N: NounPhrase>(_ object: N) -> ModifiedNoun<Self, At<N>>
  where N.Form: ArgumentForm { modified(At(object)) }

  public func from<N: NounPhrase>(_ object: N) -> ModifiedNoun<Self, From<N>>
  where N.Form: ArgumentForm { modified(From(object)) }

  public func with<N: NounPhrase>(_ object: N) -> ModifiedNoun<Self, With<N>>
  where N.Form: ArgumentForm { modified(With(object)) }

  public func about<N: NounPhrase>(_ object: N) -> ModifiedNoun<Self, About<N>>
  where N.Form: ArgumentForm { modified(About(object)) }
}

// MARK: - 動詞にかかる

extension Clause {
  public func on<N: NounPhrase>(_ object: N) -> ModifiedClause<Self, On<N>>
  where N.Form: ArgumentForm { modified(On(object)) }

  public func `in`<N: NounPhrase>(_ object: N) -> ModifiedClause<Self, In<N>>
  where N.Form: ArgumentForm { modified(In(object)) }

  public func at<N: NounPhrase>(_ object: N) -> ModifiedClause<Self, At<N>>
  where N.Form: ArgumentForm { modified(At(object)) }

  public func from<N: NounPhrase>(_ object: N) -> ModifiedClause<Self, From<N>>
  where N.Form: ArgumentForm { modified(From(object)) }

  public func with<N: NounPhrase>(_ object: N) -> ModifiedClause<Self, With<N>>
  where N.Form: ArgumentForm { modified(With(object)) }

  public func `for`<N: NounPhrase>(_ object: N) -> ModifiedClause<Self, For<N>>
  where N.Form: ArgumentForm { modified(For(object)) }

  /// work at school
  public func at<N: ActivityPlaceNoun>(_ place: N) -> ModifiedClause<Self, At<N>> { modified(At(place)) }
  /// come from school
  public func from<N: ActivityPlaceNoun>(_ place: N) -> ModifiedClause<Self, From<N>> { modified(From(place)) }
}

extension Clause where Head: TakesTo {
  /// 行き先か話し相手: went to the city / talked to him
  public func to<N: NounPhrase>(_ object: N) -> ModifiedClause<Self, To<N>>
  where N.Form: ArgumentForm { modified(To(object)) }

  /// go to school
  public func to<N: ActivityPlaceNoun>(_ place: N) -> ModifiedClause<Self, To<N>> { modified(To(place)) }
}

extension Clause where Head: TakesAbout {
  /// 話題: talked about the movie
  public func about<N: NounPhrase>(_ object: N) -> ModifiedClause<Self, About<N>>
  where N.Form: ArgumentForm { modified(About(object)) }
}

// MARK: - 目的語が空いた前置詞句

/// 前置詞の目的語が空いた節。前置詞だけが後ろに残ります: the table that `he left the phone on ▢`
public struct StrandedClause<Content: Clause, Phrase: PrepositionalPhrase, Missing: Antecedent>: _PrimitiveClause
where Phrase.Object == Gap<Missing> {
  public typealias Head = Content.Head
  public typealias Saturation = MissingObject<Missing>

  let content: Content
  let phrase: Phrase

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var clause = content._resolve(in: environment)
    phrase._attach(to: &clause, in: environment)
    return clause
  }
}

extension Clause where Saturation == Complete {
  public func on<A: Antecedent>(_ gap: Gap<A>) -> StrandedClause<Self, On<Gap<A>>, A> {
    StrandedClause(content: self, phrase: On(gap: gap))
  }
  public func `in`<A: Antecedent>(_ gap: Gap<A>) -> StrandedClause<Self, In<Gap<A>>, A> {
    StrandedClause(content: self, phrase: In(gap: gap))
  }
  public func at<A: Antecedent>(_ gap: Gap<A>) -> StrandedClause<Self, At<Gap<A>>, A> {
    StrandedClause(content: self, phrase: At(gap: gap))
  }
  public func from<A: Antecedent>(_ gap: Gap<A>) -> StrandedClause<Self, From<Gap<A>>, A> {
    StrandedClause(content: self, phrase: From(gap: gap))
  }
  public func with<A: Antecedent>(_ gap: Gap<A>) -> StrandedClause<Self, With<Gap<A>>, A> {
    StrandedClause(content: self, phrase: With(gap: gap))
  }
  public func `for`<A: Antecedent>(_ gap: Gap<A>) -> StrandedClause<Self, For<Gap<A>>, A> {
    StrandedClause(content: self, phrase: For(gap: gap))
  }
}

extension Clause where Saturation == Complete, Head: TakesTo {
  public func to<A: Antecedent>(_ gap: Gap<A>) -> StrandedClause<Self, To<Gap<A>>, A> {
    StrandedClause(content: self, phrase: To(gap: gap))
  }
}

extension Clause where Saturation == Complete, Head: TakesAbout {
  public func about<A: Antecedent>(_ gap: Gap<A>) -> StrandedClause<Self, About<Gap<A>>, A> {
    StrandedClause(content: self, phrase: About(gap: gap))
  }
}
