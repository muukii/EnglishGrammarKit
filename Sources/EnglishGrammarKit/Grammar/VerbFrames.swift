// 動詞の枠。動詞は、目的語などを { } の中に受け取って、動詞句になります。
//
//     // 動詞句
//     Buy {
//       A {
//         Gift()
//       }
//     }
//
//     // 主語の中に書くと、節
//     She {
//       Buy {
//         A {
//           Gift()
//         }
//       }
//     }
//
// どの部品を取れるかは、動詞の分類（VerbClasses.swift）で決まります。
// { } の中から文型を選ぶ所は、Nesting.swift にあります。

/// 動詞の枠に、必要な目的語や補語が入った動詞句。
///
/// - `Head`: 動詞
/// - `Pattern`: 文型と、そこに入っているもの（``SentencePattern``）
/// - `Saturation`: 必要なものがそろっているか（``EnglishGrammarKit/Saturation``）
///
/// 枠の形は動詞が決めます。準拠している protocol で、`{ }` の中に書けるものが決まります。
///
/// | 文型 | 型 | 動詞 | 中に書くもの |
/// |---|---|---|---|
/// | 第1文型 SV | ``SV`` | ``IntransitiveVerb`` | なし |
/// | 第2文型 SVC | ``SVC`` | ``LinkingVerb`` | 補語 |
/// | 第3文型 SVO | ``SVO`` | ``TransitiveVerb`` | 目的語 |
/// | 第4文型 SVOO | ``SVOO`` | ``DitransitiveVerb`` | 間接目的語、直接目的語 |
/// | 第4文型を第3文型に | ``SVOA`` | ``GiveTypeVerb`` | 目的語、`To { … }` |
/// | 第5文型 SVOC | ``SVOC`` | ``ComplexTransitiveVerb`` | 目的語、補語 |
/// | 第3文型で O が原形 | ``SVO`` | ``TakesBareInfinitiveObject`` | 動詞句 |
/// | 第5文型で C が原形 | ``SVOC`` | ``TakesBareInfinitive`` | 目的語、動詞句 |
/// | 形式主語 | ``FormalSVC`` | ``TakesFormalSubject`` | 補語、`ToInfinitive { … }` |
/// | 前置詞で相手を取る | ``SVA`` | ``PrepositionalVerb`` | `To { … }` / `For { … }` / `At { … }` |
/// | 場所も必要 | ``SVOA`` | ``PlacementVerb`` | 目的語、場所 |
///
/// 主語の `{ }` の中に書くと、節（``SubjectPredicate``）になります。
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
extension VerbFrame: Nominal, SubjectPosition, _Argument where Saturation == Subjectless {
  public typealias Number = Singular
  public typealias Referent = Thing

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase { fatalError() }
}

// MARK: - 目的語も補語も取らない動詞

extension IntransitiveVerb {
  /// 中に書くものがない動詞句:
  ///
  /// ```swift
  /// She {
  ///   Sleep()
  /// }
  /// ```
  public func callAsFunction() -> VerbFrame<Self, SV, Subjectless> { VerbFrame(SV()) }
}

extension Verb {
  @available(*, unavailable, message: "この動詞は、第1文型 SV では使えません。目的語か補語が必要です")
  public func callAsFunction() -> VerbFrame<Self, SV, Subjectless> { fatalError() }
}

// MARK: - 名詞が2つ並ぶと、文型が決まらない動詞

// `Make { He(); A { Teacher() } }` は、SVOO とも SVOC とも読めます。この2つだけは、名前を付けて書き分けます。

extension DitransitiveVerb where Self: ComplexTransitiveVerb {
  /// 第4文型 SVOO です。彼に先生を作る。
  ///
  /// - 正: She makes him a teacher.
  ///
  ///   ```swift
  ///   She {
  ///     Make(
  ///       indirectObject: .he,
  ///       directObject: A {
  ///         Teacher()
  ///       }
  ///     )
  ///   }
  ///   ```
  public func callAsFunction<I: NounPhrase, D: NounPhrase>(indirectObject: I, directObject: D)
    -> VerbFrame<Self, SVOO<I, D>, Subjectless>
  where D.Form: DirectObjectForm { VerbFrame(SVOO(indirectObject: indirectObject, directObject: directObject)) }

  /// 第5文型 SVOC です。彼を先生にする。補語が人なら、目的語と数をそろえます。
  ///
  /// - 正: She makes him a teacher.
  ///
  ///   ```swift
  ///   She {
  ///     Make(
  ///       object: .he,
  ///       complement: A {
  ///         Teacher()
  ///       }
  ///     )
  ///   }
  ///   ```
  public func callAsFunction<O: NounPhrase, C: NounPhrase>(object: O, complement: C)
    -> VerbFrame<Self, SVOC<O, C>, Subjectless>
  where C.Referent == Person, O.Number == C.Number { VerbFrame(SVOC(object: object, complement: complement)) }

  /// 第5文型 SVOC です。彼らをチームにする。
  ///
  /// - 正: She makes them a team.
  ///
  ///   ```swift
  ///   She {
  ///     Make(
  ///       object: .they,
  ///       complement: A {
  ///         Team()
  ///       }
  ///     )
  ///   }
  ///   ```
  public func callAsFunction<O: NounPhrase, C: NounPhrase>(object: O, complement: C)
    -> VerbFrame<Self, SVOC<O, C>, Subjectless>
  where C.Referent == Thing { VerbFrame(SVOC(object: object, complement: complement)) }

  @_disfavoredOverload
  @available(*, unavailable, message: "補語が人のときは、目的語と数をそろえます: make him a teacher / make them teachers")
  public func callAsFunction(object _: some NounPhrase, complement _: some NounPhrase) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(indirectObject _: some _BareSingular, directObject _: some NounPhrase) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(indirectObject _: some NounPhrase, directObject _: some _BareSingular) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(object _: some _BareSingular, complement _: some NounPhrase) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func callAsFunction(object _: some NounPhrase, complement _: some _BareSingular) -> VerbFrame<Self, SV, Subjectless> { fatalError() }
}
