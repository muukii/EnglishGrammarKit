// 程度。形容詞と副詞に、「どのくらい」を足します。
//
//     // very tall
//     Tall().degree {
//       Very()
//     }
//
//     // as quickly
//     Quickly().degree {
//       As()
//     }
//
//     // as quickly as he can
//     Quickly().degree {
//       As {
//         He {
//           Can()
//         }
//       }
//     }
//
// 中心は、いつも形容詞か副詞です。程度の語が付いても、働きは変わりません。
// だから、文に付ける場所（.adverb や補語）は、as があるかどうかを知りません。

/// 程度がある語。「とても」「同じくらい」と言える形容詞や副詞です。
///
/// - 正: `very tall` / `as quickly`
/// - 誤: `very married` / `very always` → 結婚しているかどうかや「いつも」に、程度はない
///
/// 用語: gradable（段階的な、程度を付けられる）。文法の用語です。
///
/// 出典: [Adjectives: gradable and non-gradable, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/adjectives-gradable-non-gradable?page=29)、[Comparison (grammar), Wikipedia](https://en.wikipedia.org/wiki/Comparison_(grammar))
public protocol Gradable: Word {}

/// 程度の語。形容詞や副詞の前に、1つだけ付きます: very, as
///
/// 副詞の仲間ですが、動詞にはかかりません。
///
/// ```swift
/// struct Extremely: DegreeWord { static let form = Spelling("extremely") }
/// ```
///
/// - 正: `He is very tall.`
/// - 誤: `He very runs.`
///
/// 用語: このパッケージの名前です。文法では degree modifier や degree adverb（程度の副詞）と呼びます。
///
/// 出典: [Intensifier, Wikipedia](https://en.wikipedia.org/wiki/Intensifier)
public protocol DegreeWord: Word {
  static var form: Spelling { get }
  /// The clause that the word brings with it: "as he can" in "as quickly as he can".
  func _comparison(in environment: _GrammarEnvironment) -> _ResolvedClause?
}

extension DegreeWord {
  public func _comparison(in environment: _GrammarEnvironment) -> _ResolvedClause? { nil }

  func resolved(in environment: _GrammarEnvironment) -> _ResolvedDegree {
    _ResolvedDegree(word: Self.form, comparison: _comparison(in: environment).map { [$0] } ?? [])
  }
}

// MARK: - 中心の語に、程度を付ける

/// 程度が付いた形容詞や副詞: **very** tall, **as** quickly **as he can**
///
/// 中心は `Base` です。`Base` が形容詞なら形容詞の働き、副詞なら副詞の働きをします。
///
/// - 正: `He is very tall.` / `He runs very quickly.`
/// - 誤: `He runs very tall.` → tall は very が付いても形容詞のまま
///
/// 用語: このパッケージの名前です。程度の語が付いた形です。
///
/// 出典: [Intensifier, Wikipedia](https://en.wikipedia.org/wiki/Intensifier)
public struct Graded<Base: Gradable, Degree: DegreeWord>: Phrase {
  let base: Base
  let degree: Degree
}

extension Graded: _DemandsSubject, _ComplementPosition, Complement, AdjectivePhrase where Base: Adjective {
  public typealias _SubjectDemand = _AnySubject

  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement {
    .adjective(Base.form, degree.resolved(in: environment))
  }
}

extension Graded: _ActionDescription where Base: DescribesAction {}

extension Graded: Adjectival where Base: AttributiveAdjective, Degree: _BeforeNoun {
  public func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment) {
    phrase.adjectives.append((Base.form, degree.resolved(in: environment)))
  }
}

extension Graded: Adverbial where Base: Adverb, Degree: _ComparesAdverb {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    Base._attach(degree.resolved(in: environment), to: &clause)
  }
}

extension Gradable {
  /// 程度の語を付けます。
  ///
  /// - 正: very quickly
  ///
  ///   ```swift
  ///   Quickly().degree {
  ///     Very()
  ///   }
  ///   ```
  /// - 正: as quickly as he can
  ///
  ///   ```swift
  ///   Quickly().degree {
  ///     As {
  ///       He {
  ///         Can()
  ///       }
  ///     }
  ///   }
  ///   ```
  /// - 誤: married には程度がない
  ///
  ///   ```swift
  ///   Married().degree {
  ///     Very()
  ///   }
  ///   ```
  public func degree<D: DegreeWord>(_ word: () -> D) -> Graded<Self, D> { Graded(base: self, degree: word()) }
}

extension Graded {
  @available(*, unavailable, message: "程度の語は1つだけです。very as quickly とは言えません")
  public func degree<D: DegreeWord>(_ word: () -> D) -> Self { self }
}

extension Adjective {
  @available(*, unavailable, message: "この形容詞には程度がないので、very や as は付きません。付けられるのは Gradable な語です")
  public func degree<D: DegreeWord>(_ word: () -> D) -> Self { self }
}

extension Adverb {
  @available(*, unavailable, message: "この副詞には程度がないので、very や as は付きません。付けられるのは Gradable な語です")
  public func degree<D: DegreeWord>(_ word: () -> D) -> Self { self }
}

/// What may stand in front of a noun: "a very old phone".
public protocol _BeforeNoun {}
/// What may describe a verb. "as he is" compares adjectives only.
public protocol _ComparesAdverb {}

// MARK: - very

/// とても。比べる相手はいません。
///
/// - 正: `He runs very quickly.`
/// - 誤: `He runs very quickly as he can.` → 節を連れてくるのは as
///
/// 用語: 程度の副詞（degree adverb）です。強意語（intensifier）とも呼びます。
///
/// 出典: [Intensifier, Wikipedia](https://en.wikipedia.org/wiki/Intensifier)
public struct Very: DegreeWord, _BeforeNoun, _ComparesAdverb {
  public static let form = Spelling("very")
  public init() {}

  @available(*, unavailable, message: "very は、比べる節を取れません。節を連れてくるのは as です: As { He { Can() } }")
  public init<X>(_ clause: () -> X) {}
}

extension DegreeWord where Self == Very {
  /// `Very()` と同じ:
  ///
  /// ```swift
  /// Quickly().degree {
  ///   .very
  /// }
  /// ```
  public static var very: Self { Very() }
}

// MARK: - as … as

/// 同じくらい。1つめの as です。`very` と同じ、程度の語です。
///
/// 何と同じくらいかは、中に節で書きます。その節を連れてくるのが2つめの as で、型では ``ComparisonClause`` です。
///
/// ```swift
/// He {
///   Run()
/// }
/// .adverb {
///   Quickly().degree {
///     As {
///       He {
///         Can()
///       }
///     }
///   }
/// }
///
/// // He runs as quickly as he can.
/// ```
///
/// 比べる相手が前の話で分かるときは、節を書きません: He runs **as quickly**.
///
/// 書けるのは `.degree { }` の中だけです。「〜しながら」や「〜として」の as は、別の語です。
///
/// 用語: 辞書では、1つめの as は「同じ程度に」という副詞です。この比較を equative（同等比較）と呼びます。
///
/// 出典: [as, Merriam-Webster](https://www.merriam-webster.com/dictionary/as)、[Comparison (grammar), Wikipedia](https://en.wikipedia.org/wiki/Comparison_(grammar))
public struct As<Standard: ComparisonStandard>: DegreeWord {
  public static var form: Spelling { Spelling("as") }
  let standard: Standard

  public func _comparison(in environment: _GrammarEnvironment) -> _ResolvedClause? {
    standard._comparison(in: environment)
  }
}

extension As where Standard == UnstatedStandard {
  /// 比べる相手を言わない as: as quickly
  public init() { standard = UnstatedStandard() }
}

extension As {
  /// 比べる節を取る as: as quickly **as he can**
  public init<C>(@_ComparisonBuilder _ clause: () -> ComparisonClause<C>) where Standard == ComparisonClause<C> {
    standard = clause()
  }
}

@available(*, unavailable, message: "as … as は、このままでは名詞の前に置けません。be などの補語にします")
extension As: _BeforeNoun {}

extension As: _ComparesAdverb where Standard: _AdverbStandard {}

/// 何と比べるか。比べる節か、言わないか（``UnstatedStandard``）です。
///
/// 用語: standard of comparison（比較の基準）。言語学の用語です。
///
/// 出典: [Stassen, Comparative Constructions, WALS Online](https://wals.info/chapter/121)
public protocol ComparisonStandard: Sendable {
  func _comparison(in environment: _GrammarEnvironment) -> _ResolvedClause?
}

/// 言わない、比べる相手: He runs as quickly.
///
/// 用語: このパッケージの名前です。比較の基準（standard）を言わないことを表します。
///
/// 出典: [Stassen, Comparative Constructions, WALS Online](https://wals.info/chapter/121)
public struct UnstatedStandard: ComparisonStandard {
  public func _comparison(in environment: _GrammarEnvironment) -> _ResolvedClause? { nil }
}

/// 比べる節。2つめの as が連れてくる従属節です: as quickly **as he can**
///
/// 2つめの as は「同じくらい」ではなく、節をつなぐ語です。``RelativeClause`` の that と同じ仕事をします。
///
/// 中の節では、前と同じ部分を省けます。
///
/// - 動詞句: as quickly as he can ~~run~~
/// - 補語: as tall as she is ~~tall~~
/// - 主語と be: as soon as ~~it is~~ possible（``ReducedClause``）
///
/// 用語: このパッケージの名前です。than や as が導く、比べる節を指します。
///
/// 出典: [as, Merriam-Webster](https://www.merriam-webster.com/dictionary/as)、[Comparative sentence, Wikipedia](https://en.wikipedia.org/wiki/Comparative_sentence)
public struct ComparisonClause<Content: Clause>: Clause, ComparisonStandard {
  public typealias Head = Content.Head
  public typealias Saturation = Subordinate
  public typealias Finiteness = Content.Finiteness
  public typealias Polarity = Content.Polarity
  public typealias Aspect = Content.Aspect
  public typealias Subject = Content.Subject
  public typealias Predicate = Content.Predicate

  let content: Content

  public var body: Self { self }

  public var _structure: SubjectPredicate<Finiteness, Subject, Predicate, Polarity, Aspect, Subordinate> {
    let structure = content._structure
    return SubjectPredicate(
      finiteness: structure.finiteness, subject: structure.subject, predicate: structure.predicate)
  }

  public func _comparison(in environment: _GrammarEnvironment) -> _ResolvedClause? {
    content._resolve(in: environment.innerClause())
  }
}

/// A standard that an adverb can be compared with.
public protocol _AdverbStandard {}
extension UnstatedStandard: _AdverbStandard {}
extension ComparisonClause: _AdverbStandard where Content.Saturation: _ComparesAdverb {}
extension Complete: _ComparesAdverb {}
extension OmitsVerbPhrase: _ComparesAdverb {}
extension OmitsRealSubject: _ComparesAdverb {}
extension ReducedState: _ComparesAdverb {}
@available(*, unavailable, message: "be で終わる節と比べられるのは、形容詞です。副詞なら、助動詞で終わる節にします: as quickly as he can")
extension OmitsComplement: _ComparesAdverb {}

/// 節が、比べる節になれる状態か。
public protocol _ComparisonState: Saturation {}
extension Complete: _ComparisonState {}
extension OmitsRealSubject: _ComparisonState {}
extension OmitsComplement: _ComparisonState {}
@available(*, unavailable, message: "it is を省いた節に、副詞などは付けられません。文に付けます")
extension ReducedState: _ComparisonState {}
@available(*, unavailable, message: "助動詞で終わる節に、時制や別の助動詞、完了形、副詞は付けられません: as quickly as he can")
extension OmitsVerbPhrase: _ComparisonState {}
@available(*, unavailable, message: "比べる節は、疑問文にできません")
extension Asked: _ComparisonState {}

@resultBuilder
public enum _ComparisonBuilder {
  public static func buildBlock<C: Clause>(_ clause: C) -> ComparisonClause<C>
  where C.Saturation: _ComparisonState, C.Polarity == Affirmative { ComparisonClause(content: clause) }

  // as quickly as he can. The modal moves to where modals are.
  public static func buildBlock<C: Clause, M: Modal>(_ clause: C) -> ComparisonClause<EndsWithModal<C.Subject, M>>
  where C.Predicate == _ModalAlone<M>, C.Finiteness == UnstatedTense, C.Polarity == Affirmative, C.Aspect == SimpleAspect {
    let structure = clause._structure
    return ComparisonClause(
      content: SubjectPredicate(
        finiteness: structure.predicate.modal, subject: structure.subject, predicate: VerbFrame(SV())))
  }

  // as soon as possible, from the whole clause. Only the wrapper itself: a modifier outside would lose the reduction.
  public static func buildBlock<C: Clause>(_ clause: ReducedClause<C>) -> ComparisonClause<ReducedClause<C>> {
    ComparisonClause(content: clause)
  }

  // as soon as possible
  public static func buildBlock<A: DescribesPossibility>(_ adjective: A) -> ComparisonClause<ReducedClause<ItIs<A>>> {
    ComparisonClause(
      content: FormalIt().joined(with: BeVerb().possibility(adjective)).subjectAndBe(.omitted))
  }

  @available(*, unavailable, message: "比べる節は、否定にできません。as … as は「同じくらい」なので、比べる相手の程度が必要です")
  public static func buildBlock<C: Clause>(_ clause: C) -> ComparisonClause<C>
  where C.Saturation: HasSubject, C.Polarity: _IsNegative { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "it is を省いて形容詞だけを残せるのは、possible や necessary です")
  public static func buildBlock<A: Adjective>(_ adjective: A) -> ComparisonClause<_NoClause> { fatalError() }

  @_disfavoredOverload
  @available(*, unavailable, message: "As の { } の中には、比べる節を1つ書きます: As { He { Can() } }")
  public static func buildBlock(_ parts: Any...) -> ComparisonClause<_NoClause> { fatalError() }
}

public typealias _NoClause = SubjectPredicate<UnstatedTense, FormalIt, _NoPhrase, Affirmative, SimpleAspect, Complete>

// MARK: - 動詞にかける

/// An adverb that was checked against the clause or verb phrase in front of it.
public struct _AttachedAdverb<Phrase: VerbHeaded, A: Adverbial>: Sendable {
  let adverb: A
}

extension VerbHeaded {
  /// 副詞を付けます。語の位置は、副詞の種類で決まります。
  ///
  /// `very` や `as … as` が付いた副詞も、同じ場所に入ります。
  ///
  /// - 正: He runs quickly.
  ///
  ///   ```swift
  ///   He {
  ///     Run()
  ///   }
  ///   .adverb {
  ///     Quickly()
  ///   }
  ///   ```
  /// - 正: He always runs.
  ///
  ///   ```swift
  ///   He {
  ///     Run()
  ///   }
  ///   .adverb {
  ///     Always()
  ///   }
  ///   ```
  /// - 誤: 動詞にかかるのは副詞
  ///
  ///   ```swift
  ///   He {
  ///     Run()
  ///   }
  ///   .adverb {
  ///     Tall()
  ///   }
  ///   ```
  public func adverb<A: Adverbial>(
    @_AdverbBuilder content adverb: () -> _AttachedAdverb<Self, A>
  ) -> Modified<A> { modified(adverb().adverb) }
}

extension _VerbPhraseCore {
  /// 副詞を付けます。
  public func adverb<A: Adverbial>(
    @_AdverbBuilder content adverb: () -> _AttachedAdverb<Self, A>
  ) -> ModifiedVerb<Self, A> { modified(adverb().adverb) }
}

@resultBuilder
public enum _AdverbBuilder {
  // The end is the plain place for these. `.manner(…)` puts them before the verb.
  public static func buildBlock<H: VerbHeaded, A: MannerAdverb>(_ adverb: A) -> _AttachedAdverb<H, AtEnd<A>> {
    _AttachedAdverb(adverb: AtEnd())
  }

  public static func buildBlock<H: VerbHeaded, A: _PlacedAdverb>(_ adverb: A) -> _AttachedAdverb<H, A> {
    _AttachedAdverb(adverb: adverb)
  }

  public static func buildBlock<H: VerbHeaded, A: DirectionAdverb>(_ adverb: A) -> _AttachedAdverb<H, A>
  where H.Head: TakesDirectionAdverb { _AttachedAdverb(adverb: adverb) }

  public static func buildBlock<H: VerbHeaded, A: Adverb, D: DegreeWord>(
    _ adverb: Graded<A, D>
  ) -> _AttachedAdverb<H, Graded<A, D>> where D: _ComparesAdverb { _AttachedAdverb(adverb: adverb) }

  @_disfavoredOverload
  @available(*, unavailable, message: "形容詞は動詞にかかりません。動詞にかかるのは副詞です: He runs quickly.")
  public static func buildBlock<H: VerbHeaded, A: AdjectivePhrase>(_ adjective: A) -> _AttachedAdverb<H, NoTime> {
    fatalError()
  }

  @_disfavoredOverload
  @available(*, unavailable, message: ".adverb の { } の中には、副詞を1つ書きます: .adverb { Quickly() }")
  public static func buildBlock<H: VerbHeaded>(_ parts: Any...) -> _AttachedAdverb<H, NoTime> { fatalError() }
}
