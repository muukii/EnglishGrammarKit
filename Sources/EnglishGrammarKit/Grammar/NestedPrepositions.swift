// 前置詞の目的語を、入れ子で書く形。
//
//     He { Leave { It() } }.on { The { Table() } }   // on the table は leave にかかる
//     The { Phone() }.on { The { Table() } }         // on the table は phone にかかる
//
// 型は、`.on(…)` と引数で書いたときと同じです。
//
// Each preposition has one function for verbs and one for nouns. The result builder looks at the object, and at the
// kind of phrase that the preposition is attached to, and picks the type. The label `content` keeps these functions
// apart from `.on(…)`.

/// A preposition's object that was checked against the phrase in front of it.
public struct _Attached<Phrase, P: Preposition, Result>: Sendable {
  let result: @Sendable (Phrase) -> Result
}

extension VerbHeaded {
  /// `.on(…)` の目的語を、中に書きます。
  public func on<Result>(@_ObjectBuilder content object: () -> _Attached<Self, OnPreposition, Result>) -> Result { object().result(self) }

  /// `.in(…)` の目的語を、中に書きます。
  public func `in`<Result>(@_ObjectBuilder content object: () -> _Attached<Self, InPreposition, Result>) -> Result { object().result(self) }

  /// `.at(…)` の目的語を、中に書きます。
  public func at<Result>(@_ObjectBuilder content object: () -> _Attached<Self, AtPreposition, Result>) -> Result { object().result(self) }

  /// `.from(…)` の目的語を、中に書きます。
  public func from<Result>(@_ObjectBuilder content object: () -> _Attached<Self, FromPreposition, Result>) -> Result { object().result(self) }

  /// `.with(…)` の目的語を、中に書きます。
  public func with<Result>(@_ObjectBuilder content object: () -> _Attached<Self, WithPreposition, Result>) -> Result { object().result(self) }

  /// `.for(…)` の目的語を、中に書きます。
  public func `for`<Result>(@_ObjectBuilder content object: () -> _Attached<Self, ForPreposition, Result>) -> Result { object().result(self) }
}

extension VerbHeaded where Head: TakesTo {
  /// `.to(…)` の目的語を、中に書きます。
  public func to<Result>(@_ObjectBuilder content object: () -> _Attached<Self, ToPreposition, Result>) -> Result { object().result(self) }
}

extension VerbHeaded where Head: TakesAbout {
  /// `.about(…)` の目的語を、中に書きます。
  public func about<Result>(@_ObjectBuilder content object: () -> _Attached<Self, AboutPreposition, Result>) -> Result { object().result(self) }
}

extension NounHeaded where Form: TakesPrepositionalPhrase {
  /// `.on(…)` の目的語を、中に書きます。
  public func on<Result>(@_ObjectBuilder content object: () -> _Attached<Self, OnPreposition, Result>) -> Result { object().result(self) }

  /// `.in(…)` の目的語を、中に書きます。
  public func `in`<Result>(@_ObjectBuilder content object: () -> _Attached<Self, InPreposition, Result>) -> Result { object().result(self) }

  /// `.at(…)` の目的語を、中に書きます。
  public func at<Result>(@_ObjectBuilder content object: () -> _Attached<Self, AtPreposition, Result>) -> Result { object().result(self) }

  /// `.from(…)` の目的語を、中に書きます。
  public func from<Result>(@_ObjectBuilder content object: () -> _Attached<Self, FromPreposition, Result>) -> Result { object().result(self) }

  /// `.with(…)` の目的語を、中に書きます。
  public func with<Result>(@_ObjectBuilder content object: () -> _Attached<Self, WithPreposition, Result>) -> Result { object().result(self) }

  /// `.about(…)` の目的語を、中に書きます。
  public func about<Result>(@_ObjectBuilder content object: () -> _Attached<Self, AboutPreposition, Result>) -> Result { object().result(self) }
}

/// Finds the type for a prepositional phrase after `Phrase`.
@resultBuilder
public enum _ObjectBuilder {
  // MARK: 動詞にかかる

  @_disfavoredOverload
  public static func buildBlock<H: VerbHeaded, P, N: PrepositionObject>(_ object: N) -> _Attached<H, P, H.Modified<PrepositionalPhrase<P, N>>>
  { _Attached { $0.modified(PrepositionalPhrase(object)) } }

  public static func buildBlock<H: _VerbPhraseCore, P, N: PrepositionObject>(_ object: N) -> _Attached<H, P, ModifiedVerb<H, PrepositionalPhrase<P, N>>>
  { _Attached { $0.modified(PrepositionalPhrase(object)) } }

  // go to school
  @_disfavoredOverload
  public static func buildBlock<H: VerbHeaded, P: TakesActivityPlace, N: ActivityPlaceNoun>(_ place: N) -> _Attached<H, P, H.Modified<PrepositionalPhrase<P, N>>>
  { _Attached { $0.modified(PrepositionalPhrase(place)) } }

  public static func buildBlock<H: _VerbPhraseCore, P: TakesActivityPlace, N: ActivityPlaceNoun>(_ place: N) -> _Attached<H, P, ModifiedVerb<H, PrepositionalPhrase<P, N>>>
  { _Attached { $0.modified(PrepositionalPhrase(place)) } }

  // the table that he left it on ▢
  public static func buildBlock<H: Clause, P, A: Antecedent>(_ gap: Gap<A>) -> _Attached<H, P, H.Stranding<P, A>>
  where H.Saturation == Complete, H.Predicate.Saturation == Subjectless { _Attached { $0.stranded(P.self, gap) } }

  // music to listen to ▢
  public static func buildBlock<H: _VerbPhraseCore, P, A: Antecedent>(_ gap: Gap<A>) -> _Attached<H, P, StrandedPreposition<H, P, A>>
  where H.Saturation == Subjectless { _Attached { $0.stranded(P.self, gap) } }

  @_disfavoredOverload
  public static func buildBlock<H: VerbPhrase, P, A: Antecedent>(_ gap: Gap<A>) -> _Attached<H, P, H.StrandingPhrase<P, A>>
  where H.Saturation == Subjectless, H.Predicate.Saturation == Subjectless { _Attached { $0.stranded(P.self, gap) } }

  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public static func buildBlock<H: VerbHeaded, P, A: Antecedent>(_ gap: Gap<A>) -> _Attached<H, P, SubjectPredicate<H.Finiteness, H.Subject, H.Predicate, H.Polarity, H.Aspect, MissingPrepositionObject<Complete, A>>>
  where H.Saturation == Asked { fatalError() }

  // MARK: 名詞にかかる

  @_disfavoredOverload
  public static func buildBlock<H: NounHeaded, P, N: PrepositionObject>(_ object: N) -> _Attached<H, P, ModifiedNoun<H, PrepositionalPhrase<P, N>>>
  { _Attached { $0.modified(PrepositionalPhrase(object)) } }

  // 限定詞の内側に入ります: the [phone on the table]
  public static func buildBlock<C, D, P, N: PrepositionObject>(_ object: N) -> _Attached<DeterminedNoun<C, D>, P, DeterminedNoun<ModifiedNoun<C, PrepositionalPhrase<P, N>>, D>>
  { _Attached { $0.inserting(PrepositionalPhrase(object)) } }

  // MARK: 目的語になれないもの

  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public static func buildBlock<H, P, N: _BareSingular>(_ object: N) -> _Attached<H, P, H> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "前置詞の { } の中には、目的語になる名詞句か動名詞を1つ書きます: .on { The { Table() } }")
  public static func buildBlock<H, P>(_ parts: Any...) -> _Attached<H, P, H> { fatalError() }
}
