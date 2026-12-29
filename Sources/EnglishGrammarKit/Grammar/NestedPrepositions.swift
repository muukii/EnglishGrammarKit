// 名詞や動詞にかかる前置詞句。前置詞の目的語は、{ } の中に書きます。
//
//     // on the table は leave にかかる
//     He {
//       Leave {
//         It()
//       }
//     }
//     .on {
//       The {
//         Table()
//       }
//     }
//
//     // on the table は phone にかかる
//     The {
//       Phone()
//     }
//     .on {
//       The {
//         Table()
//       }
//     }
//
// The result builder looks at the object and picks the type. The functions return
// `SubjectPredicate<…>` and `ModifiedNoun<…>`, not just a type parameter: a bare parameter would become `Any` inside
// `print(…)`, before the compiler has read the closure.

// MARK: - 節にかかる

extension Clause {
  /// on the table。動詞にかかります。目的語は `{ }` の中に書きます。
  public func on<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, OnPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// in the room。動詞にかかります。目的語は `{ }` の中に書きます。
  public func `in`<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, InPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// at school。動詞にかかります。目的語は `{ }` の中に書きます。
  public func at<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, AtPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// from school。動詞にかかります。目的語は `{ }` の中に書きます。
  public func from<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, FromPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// with him。動詞にかかります。目的語は `{ }` の中に書きます。
  public func with<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, WithPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// for him。動詞にかかります。目的語は `{ }` の中に書きます。
  public func `for`<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, ForPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }
}

extension Clause where Head: TakesTo {
  /// to school。動詞にかかります。目的語は `{ }` の中に書きます。
  public func to<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, ToPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }
}

extension Clause where Head: TakesAbout {
  /// about the movie。動詞にかかります。目的語は `{ }` の中に書きます。
  public func about<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, AboutPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }
}

// MARK: - 動詞句にかかる

extension _VerbPhraseCore {
  /// on the table。動詞にかかります。目的語は `{ }` の中に書きます。
  public func on<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, OnPreposition, O>
  ) -> O.Predicate { object().predicate(self) }

  /// in the room。動詞にかかります。目的語は `{ }` の中に書きます。
  public func `in`<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, InPreposition, O>
  ) -> O.Predicate { object().predicate(self) }

  /// at school。動詞にかかります。目的語は `{ }` の中に書きます。
  public func at<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, AtPreposition, O>
  ) -> O.Predicate { object().predicate(self) }

  /// from school。動詞にかかります。目的語は `{ }` の中に書きます。
  public func from<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, FromPreposition, O>
  ) -> O.Predicate { object().predicate(self) }

  /// with him。動詞にかかります。目的語は `{ }` の中に書きます。
  public func with<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, WithPreposition, O>
  ) -> O.Predicate { object().predicate(self) }

  /// for him。動詞にかかります。目的語は `{ }` の中に書きます。
  public func `for`<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, ForPreposition, O>
  ) -> O.Predicate { object().predicate(self) }
}

extension _VerbPhraseCore where Head: TakesTo {
  /// to school。動詞にかかります。目的語は `{ }` の中に書きます。
  public func to<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, ToPreposition, O>
  ) -> O.Predicate { object().predicate(self) }
}

extension _VerbPhraseCore where Head: TakesAbout {
  /// about the movie。動詞にかかります。目的語は `{ }` の中に書きます。
  public func about<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, AboutPreposition, O>
  ) -> O.Predicate { object().predicate(self) }
}

// 否定や完了形の動詞句: not to go with him
extension SubjectPredicate where Saturation: LacksSubject {
  /// on the table。動詞にかかります。目的語は `{ }` の中に書きます。
  public func on<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, OnPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// in the room。動詞にかかります。目的語は `{ }` の中に書きます。
  public func `in`<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, InPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// at school。動詞にかかります。目的語は `{ }` の中に書きます。
  public func at<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, AtPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// from school。動詞にかかります。目的語は `{ }` の中に書きます。
  public func from<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, FromPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// with him。動詞にかかります。目的語は `{ }` の中に書きます。
  public func with<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, WithPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }

  /// for him。動詞にかかります。目的語は `{ }` の中に書きます。
  public func `for`<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, ForPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }
}

extension SubjectPredicate where Saturation: LacksSubject, Head: TakesTo {
  /// to school。動詞にかかります。目的語は `{ }` の中に書きます。
  public func to<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, ToPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }
}

extension SubjectPredicate where Saturation: LacksSubject, Head: TakesAbout {
  /// about the movie。動詞にかかります。目的語は `{ }` の中に書きます。
  public func about<O: _Outcome>(
    @_ObjectBuilder _ object: () -> _Attached<Self, AboutPreposition, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> { attaching(object()) }
}

// MARK: - 名詞にかかる

extension NounHeaded where Form: TakesPrepositionalPhrase {
  /// on the table。名詞にかかります。目的語は `{ }` の中に書きます。
  @_disfavoredOverload
  public func on<N>(
    @_NounObjectBuilder _ object: () -> _Object<OnPreposition, N>
  ) -> ModifiedNoun<Self, On<N>> { modified(object().phrase) }

  /// in the room。名詞にかかります。目的語は `{ }` の中に書きます。
  @_disfavoredOverload
  public func `in`<N>(
    @_NounObjectBuilder _ object: () -> _Object<InPreposition, N>
  ) -> ModifiedNoun<Self, In<N>> { modified(object().phrase) }

  /// at school。名詞にかかります。目的語は `{ }` の中に書きます。
  @_disfavoredOverload
  public func at<N>(
    @_NounObjectBuilder _ object: () -> _Object<AtPreposition, N>
  ) -> ModifiedNoun<Self, At<N>> { modified(object().phrase) }

  /// from school。名詞にかかります。目的語は `{ }` の中に書きます。
  @_disfavoredOverload
  public func from<N>(
    @_NounObjectBuilder _ object: () -> _Object<FromPreposition, N>
  ) -> ModifiedNoun<Self, From<N>> { modified(object().phrase) }

  /// with him。名詞にかかります。目的語は `{ }` の中に書きます。
  @_disfavoredOverload
  public func with<N>(
    @_NounObjectBuilder _ object: () -> _Object<WithPreposition, N>
  ) -> ModifiedNoun<Self, With<N>> { modified(object().phrase) }

  /// about the movie。名詞にかかります。目的語は `{ }` の中に書きます。
  @_disfavoredOverload
  public func about<N>(
    @_NounObjectBuilder _ object: () -> _Object<AboutPreposition, N>
  ) -> ModifiedNoun<Self, About<N>> { modified(object().phrase) }
}

// 限定詞の内側に入ります: the [phone on the table]
extension DeterminedNoun {
  /// on the table。名詞にかかります。目的語は `{ }` の中に書きます。
  public func on<N>(
    @_NounObjectBuilder _ object: () -> _Object<OnPreposition, N>
  ) -> DeterminedNoun<ModifiedNoun<Content, On<N>>, D> { inserting(object().phrase) }

  /// in the room。名詞にかかります。目的語は `{ }` の中に書きます。
  public func `in`<N>(
    @_NounObjectBuilder _ object: () -> _Object<InPreposition, N>
  ) -> DeterminedNoun<ModifiedNoun<Content, In<N>>, D> { inserting(object().phrase) }

  /// at school。名詞にかかります。目的語は `{ }` の中に書きます。
  public func at<N>(
    @_NounObjectBuilder _ object: () -> _Object<AtPreposition, N>
  ) -> DeterminedNoun<ModifiedNoun<Content, At<N>>, D> { inserting(object().phrase) }

  /// from school。名詞にかかります。目的語は `{ }` の中に書きます。
  public func from<N>(
    @_NounObjectBuilder _ object: () -> _Object<FromPreposition, N>
  ) -> DeterminedNoun<ModifiedNoun<Content, From<N>>, D> { inserting(object().phrase) }

  /// with him。名詞にかかります。目的語は `{ }` の中に書きます。
  public func with<N>(
    @_NounObjectBuilder _ object: () -> _Object<WithPreposition, N>
  ) -> DeterminedNoun<ModifiedNoun<Content, With<N>>, D> { inserting(object().phrase) }

  /// about the movie。名詞にかかります。目的語は `{ }` の中に書きます。
  public func about<N>(
    @_NounObjectBuilder _ object: () -> _Object<AboutPreposition, N>
  ) -> DeterminedNoun<ModifiedNoun<Content, About<N>>, D> { inserting(object().phrase) }
}

// MARK: - 動詞にかかる前置詞の目的語

/// A preposition's object that was checked against the clause or verb phrase in front of it.
public struct _Attached<Phrase: VerbHeaded, P: Preposition, Outcome: _Outcome>: Sendable {
  let predicate: @Sendable (Phrase.Predicate) -> Outcome.Predicate
}

/// What the predicate becomes, and what is still missing after that.
public protocol _Outcome {
  associatedtype Predicate: _VerbPhraseCore
  associatedtype Saturation: EnglishGrammarKit.Saturation
}

public enum _Becomes<Predicate: _VerbPhraseCore, Saturation: EnglishGrammarKit.Saturation>: _Outcome {}

extension VerbHeaded {
  fileprivate func attaching<P, O>(
    _ object: _Attached<Self, P, O>
  ) -> SubjectPredicate<Finiteness, Subject, O.Predicate, Polarity, Aspect, O.Saturation> {
    let structure = _structure
    return SubjectPredicate(
      finiteness: structure.finiteness, subject: structure.subject, predicate: object.predicate(structure.predicate))
  }
}

@resultBuilder
public enum _ObjectBuilder {
  // on the table
  public static func buildBlock<H: VerbHeaded, P, N: PrepositionObject>(
    _ object: N
  ) -> _Attached<H, P, _Becomes<ModifiedVerb<H.Predicate, PrepositionalPhrase<P, N>>, H.Saturation>> {
    _Attached { $0.modified(PrepositionalPhrase(filledWith: object)) }
  }

  // to school
  public static func buildBlock<H: VerbHeaded, P: TakesActivityPlace, N: ActivityPlaceNoun>(
    _ place: N
  ) -> _Attached<H, P, _Becomes<ModifiedVerb<H.Predicate, PrepositionalPhrase<P, N>>, H.Saturation>> {
    _Attached { $0.modified(PrepositionalPhrase(filledWith: place)) }
  }

  // the table that he left it on ▢
  public static func buildBlock<H: Clause, P, A: Antecedent>(
    _ gap: Gap<A>
  ) -> _Attached<H, P, _Becomes<StrandedPreposition<H.Predicate, P, A>, MissingPrepositionObject<Complete, A>>>
  where H.Saturation == Complete, H.Predicate.Saturation == Subjectless { _Attached { $0.stranded(P.self, gap) } }

  // music to listen to ▢
  public static func buildBlock<H: VerbPhrase, P, A: Antecedent>(
    _ gap: Gap<A>
  ) -> _Attached<H, P, _Becomes<StrandedPreposition<H.Predicate, P, A>, MissingPrepositionObject<Subjectless, A>>>
  where H.Saturation == Subjectless, H.Predicate.Saturation == Subjectless { _Attached { $0.stranded(P.self, gap) } }

  @available(*, unavailable, message: "疑問文にしたあとで、場所は空けられません。What { … } の中では、.question() を使いません")
  public static func buildBlock<H: Clause, P, A: Antecedent>(
    _ gap: Gap<A>
  ) -> _Attached<H, P, _Becomes<H.Predicate, MissingPrepositionObject<Complete, A>>>
  where H.Saturation == Asked { fatalError() }

  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public static func buildBlock<H: VerbHeaded, P, N: _BareSingular>(
    _ object: N
  ) -> _Attached<H, P, _Becomes<H.Predicate, H.Saturation>> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "前置詞の { } の中には、目的語になる名詞句か動名詞を1つ書きます: .on { The { Table() } }")
  public static func buildBlock<H: VerbHeaded, P>(
    _ parts: Any...
  ) -> _Attached<H, P, _Becomes<H.Predicate, H.Saturation>> { fatalError() }
}

// MARK: - 名詞にかかる前置詞の目的語

public struct _Object<P: Preposition, N: PrepositionObject>: Sendable {
  let phrase: PrepositionalPhrase<P, N>
}

@resultBuilder
public enum _NounObjectBuilder {
  public static func buildBlock<P, N: PrepositionObject>(_ object: N) -> _Object<P, N> {
    _Object(phrase: PrepositionalPhrase(filledWith: object))
  }

  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public static func buildBlock<P, N: _BareSingular>(_ object: N) -> _Object<P, It> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "前置詞の { } の中には、目的語になる名詞句か動名詞を1つ書きます: .on { The { Table() } }")
  public static func buildBlock<P>(_ parts: Any...) -> _Object<P, It> { fatalError() }
}
