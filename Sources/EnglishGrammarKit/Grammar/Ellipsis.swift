// 省略。前に出たのと同じ部分は、言わずに済ませます。
//
//     He { Can() }                                  he can ▢        動詞句の省略
//     She { Be() }                                  she is ▢        補語の省略
//     FormalIt { Be { Possible(); OmittedToInfinitive() } }
//                                                   it is possible ▢   本当の主語の省略
//       .subjectAndBe(.omitted)                     possible        主語と be の省略
//
// 省いた部分は、英文には出ませんが、型と木には残ります。

/// 前と同じ部分を省いた節。何を省いたかは、周りの文で決まります。
///
/// いまは、比べる節（``ComparisonClause``）の中だけで使えます。
///
/// - 正: `He runs as quickly as he can.`
/// - 誤: `He { Can() }.render()` → 何ができるのか、分からない
public protocol Elliptical: HasSubject {}

/// 動詞句を省いた状態: as quickly as he can ~~run~~
public enum OmitsVerbPhrase: Elliptical {}

/// 補語を省いた状態: as tall as she is ~~tall~~
public enum OmitsComplement: Elliptical {}

/// 形式主語の it に対する、本当の主語を省いた状態: as soon as it is possible ~~to reply~~
public enum OmitsRealSubject: Elliptical {}

/// 主語と be を省いた状態: as soon as ~~it is~~ possible
public enum ReducedState: Elliptical {}

/// 主語を付けると、動詞句を省いた節になる動詞句。
public enum SubjectlessOmittingVerbPhrase: LacksSubject { public typealias WithSubject = OmitsVerbPhrase }

/// ``FormalIt`` を付けると、本当の主語を省いた節になる動詞句。
public enum SubjectlessOmittingRealSubject: LacksSubject { public typealias WithSubject = OmitsRealSubject }

/// 主語を付けると、補語を省いた節になる動詞句。
public enum SubjectlessOmittingComplement: LacksSubject { public typealias WithSubject = OmitsComplement }

extension VerbHeaded where Saturation: Elliptical {
  @available(*, unavailable, message: "省いた部分が何か分からないので、これだけでは文になりません。as … as の比べる節の中で使います: As { He { Can() } }")
  public func render() -> Rendering { fatalError() }
}

/// 言わないことを表します。
public enum Omission: Sendable { case omitted }

// MARK: - 助動詞や be で終わる

/// 言わない動詞。周りの文の動詞と同じ意味です。
public struct OmittedVerb: Verb {
  public static var forms: VerbForms { .omitted }
}

/// 言わない動詞句: he can ~~run~~
public typealias OmittedVerbPhrase = VerbFrame<OmittedVerb, SV, SubjectlessOmittingVerbPhrase>

/// 助動詞で終わる節: he can ~~run~~
public typealias EndsWithModal<Subject: SubjectPosition, M: Modal> =
  SubjectPredicate<M, Subject, OmittedVerbPhrase, Affirmative, SimpleAspect, OmitsVerbPhrase>

/// 言わない補語: she is ~~tall~~
public struct OmittedComplement: _ComplementPosition {
  public typealias _SubjectDemand = _AnySubject

  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement { .omitted }
}

extension BeVerb {
  /// 補語を省いた be: as tall as she **is**
  public func callAsFunction() -> VerbFrame<BeVerb, SVC<OmittedComplement>, SubjectlessOmittingComplement> {
    phrase(SVC(complement: OmittedComplement()))
  }
}

/// A predicate with only a modal: "can" in "he can".
///
/// The modal belongs to the finiteness of the clause, and ``ComparisonClause`` puts it there. It can't go there right
/// away: when the compiler doesn't know the finiteness of `She { … }` before it has read the closure, it tries every
/// `.tense(…)` and `.modal(…)`, and can't explain a mistake in a long sentence anymore.
public struct _ModalAlone<M: Modal>: _VerbPhraseCore {
  public typealias Head = OmittedVerb
  public typealias Saturation = SubjectlessOmittingVerbPhrase
  public typealias _SubjectDemand = _AnySubject

  let modal: M

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    modal._decide(&environment)
    return OmittedVerbPhrase(SV())._resolve(in: environment)
  }
}

// MARK: - it is possible

/// 言わない to 不定詞。``FormalIt`` の本当の主語が、文の動詞と同じときに書きます。
///
/// ```swift
/// She {
///   Reply()
/// }.adverb {
///   Soon().degree {
///     As {
///       FormalIt {
///         Be {
///           Possible()
///           OmittedToInfinitive()  // (to reply)
///         }
///       }
///     }
///   }
/// }
/// // She replies as soon as it is possible.
/// ```
public struct OmittedToInfinitive: VerbalPhrase {
  public init() {}
}

/// it is possible (to …) の形の節。
public typealias ItIs<A: DescribesPossibility> = SubjectPredicate<
  UnstatedTense, FormalIt, VerbFrame<BeVerb, FormalSVC<A, OmittedVerbPhrase>, SubjectlessOmittingRealSubject>,
  Affirmative, SimpleAspect, OmitsRealSubject
>

extension Verb {
  func possibility<A: DescribesPossibility>(
    _ adjective: A
  ) -> VerbFrame<Self, FormalSVC<A, OmittedVerbPhrase>, SubjectlessOmittingRealSubject> {
    phrase(FormalSVC(complement: adjective, realSubject: ToInfinitive(modifier: VerbFrame(SV()))))
  }
}

/// 主語と be を省いた節: as soon as ~~it is~~ possible
///
/// possible だけが残っていますが、もとは it is possible という節です。型には、もとの節が残ります。
public struct ReducedClause<Content: Clause>: Clause {
  public typealias Head = Content.Head
  public typealias Saturation = ReducedState
  public typealias Finiteness = Content.Finiteness
  public typealias Polarity = Content.Polarity
  public typealias Aspect = Content.Aspect
  public typealias Subject = Content.Subject
  public typealias Predicate = Content.Predicate

  let content: Content

  public var body: Self { self }

  public var _structure: SubjectPredicate<Finiteness, Subject, Predicate, Polarity, Aspect, ReducedState> {
    let structure = content._structure
    return SubjectPredicate(
      finiteness: structure.finiteness, subject: structure.subject, predicate: structure.predicate)
  }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var clause = content._resolve(in: environment)
    clause.isReduced = true
    return clause
  }
}

extension Clause
where
  Subject == FormalIt, Saturation == OmitsRealSubject,
  Finiteness == UnstatedTense, Polarity == Affirmative, Aspect == SimpleAspect
{
  /// 主語と be（it is）を省きます: as soon as possible
  public func subjectAndBe<A: DescribesPossibility>(_: Omission) -> ReducedClause<Self>
  where Predicate == ItIs<A>.Predicate { ReducedClause(content: self) }

  @_disfavoredOverload
  @available(*, unavailable, message: "it is を省けるのは、it is possible のように、形容詞だけが残る節です。副詞などは付けません")
  public func subjectAndBe(_: Omission) -> ReducedClause<Self> { fatalError() }
}
