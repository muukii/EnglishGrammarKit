// 助動詞、完了形、否定。時制と同じく、動詞のまとまりの形を変えます。
//
// 動詞のまとまりでは、先頭の1語だけが時制を持ちます。並ぶ順番は決まっていて、runtimeが並べます。
//
//     助動詞 + have + 動詞     can have bought
//
// 書く順番は自由です。.modal(Can()).perfect() でも .perfect().modal(Can()) でも同じ文になります。

// MARK: - 助動詞

/// 助動詞。動詞の前に1つだけ付き、後ろの動詞は原形になります。
///
/// 主語が三人称単数でも s は付きません。疑問文や否定文に do も要りません。
///
/// - 正: `She can go.` / `Can she go?` / `She cannot go.`
/// - 誤: `She can goes.` / `She can went.` / `Does she can go?`
public protocol Modal: Word {
  static var _forms: _ModalForms { get }
}

/// 助動詞が付いた形: She **can** go.
///
/// ```swift
/// Go(subject: She()).modal(Can())
/// // ModalVerb<VerbFrame<GoVerb, SV<She>, Complete>, Can>
/// ```
public struct ModalVerb<Content: VerbHeaded, M: Modal>: _PrimitiveVerbHeaded {
  public typealias Aspect = Content.Aspect
  public typealias Polarity = Content.Polarity
  public typealias Head = Content.Head
  public typealias Saturation = Finite<Content.Saturation>

  let content: Content

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    environment.modal = M._forms
    return content._resolve(in: environment)
  }
}

extension ModalVerb: Clause where Content.Saturation: HasSubject {}
extension ModalVerb: Sentence where Content.Saturation: Independent {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に、助動詞は置けません。to can ではなく to be able to とします")
extension ModalVerb: VerbPhrase, Phrase where Content.Saturation: Nonfinite {}

/// 助動詞を付けられる状態。主語があって、時制も助動詞もまだない節です。
///
/// - 正: `She can go.`
/// - 誤: `She will can go.` → will be able to go / `to can go` → to be able to go
public protocol TakesModal: Saturation {}

extension Complete: TakesModal {}
extension Question: TakesModal where Base: TakesModal {}
extension MissingSubject: TakesModal {}
extension MissingObject: TakesModal {}
extension MissingComplement: TakesModal {}
extension MissingPrepositionObject: TakesModal where Base: TakesModal {}

@available(*, unavailable, message: "時制か助動詞が、もう決まっています。助動詞は1つの節に1つだけです。will can ではなく will be able to とします")
extension Finite: TakesModal {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に、助動詞は置けません。to can ではなく to be able to とします")
extension Subjectless: TakesModal {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に、助動詞は置けません。to can ではなく to be able to とします")
extension SubjectlessPerfect: TakesModal {}

extension VerbHeaded where Saturation: TakesModal {
  /// 助動詞を付けます。
  ///
  /// - 正: `Go(subject: She()).modal(Can())` → She can go.
  public func modal<M: Modal>(_ modal: M) -> ModalVerb<Self, M> { ModalVerb(content: self) }
}

// MARK: - 完了形

/// 短縮形で書くことを表します: don't, you've
public enum Contraction: Sendable { case contracted }

/// 完了形を作る have。後ろの動詞は過去分詞になります。
public protocol PerfectAuxiliary: Word {
  static var _style: _HaveStyle { get }
}

/// 完了形の have: She **has** bought it.
public enum Have: PerfectAuxiliary { public static let _style = _HaveStyle.full }
/// 短縮した have: you**'ve** bought it
public enum ContractedHave: PerfectAuxiliary { public static let _style = _HaveStyle.contracted }

/// 完了形: She **has bought** it.
///
/// 現在完了は、過去のことが今につながっていることを表します。いつのことかを言うときは、過去形にします。
///
/// - 正: `She has bought it.` / `She bought it yesterday.`
/// - 誤: `She has bought it yesterday.`
public struct PerfectVerb<Content: VerbHeaded, Auxiliary: PerfectAuxiliary>: _PrimitiveVerbHeaded {
  public typealias Aspect = PerfectAspect
  public typealias Polarity = Content.Polarity
  public typealias Head = Content.Head
  public typealias Saturation = Content.Saturation._Perfect

  let content: Content

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    environment.perfect = Auxiliary._style
    return content._resolve(in: environment)
  }
}

extension PerfectVerb: Clause where Content.Saturation._Perfect: HasSubject {}
extension PerfectVerb: VerbPhrase, Phrase where Content.Saturation._Perfect: Nonfinite {}
extension PerfectVerb: Sentence where Content.Saturation._Perfect: Independent {}

extension VerbHeaded where Aspect == SimpleAspect {
  /// 完了形にします: She has bought it. / having bought it
  ///
  /// 過去形にすると had bought、助動詞を付けると can have bought になります。
  public func perfect() -> PerfectVerb<Self, Have> { PerfectVerb(content: self) }
}

extension VerbHeaded where Saturation: HasSubject, Aspect == SimpleAspect {
  /// 短縮形の完了形にします: you've bought it
  ///
  /// 短くするのは、人称代名詞のすぐ後ろだけです。ほかの所では短くしません。
  public func perfect(_: Contraction) -> PerfectVerb<Self, ContractedHave> { PerfectVerb(content: self) }
}

// MARK: - 否定

/// 否定の not。
public protocol Negation: Word {
  static var _polarity: _Polarity { get }
}

/// 否定の not: does **not** go
public enum Not: Negation { public static let _polarity = _Polarity.negative(.full) }
/// 短縮した否定: does**n't** go
public enum ContractedNot: Negation { public static let _polarity = _Polarity.negative(.contracted) }

/// 否定が付いた形: She **does not** go.
///
/// be 以外の動詞には do / does / did が付き、動詞は原形に戻ります。
public struct NegatedVerb<Content: VerbHeaded, N: Negation>: _PrimitiveVerbHeaded {
  public typealias Aspect = Content.Aspect
  public typealias Polarity = Negative
  public typealias Head = Content.Head
  public typealias Saturation = Content.Saturation

  let content: Content

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    environment.polarity = N._polarity
    return content._resolve(in: environment)
  }
}

extension NegatedVerb: Clause where Content.Saturation: HasSubject {}
extension NegatedVerb: VerbPhrase, Phrase where Content.Saturation: Nonfinite {}
extension NegatedVerb: Sentence where Content.Saturation: Independent {}

extension VerbHeaded where Polarity == Affirmative {
  /// 否定にします。
  ///
  /// 助動詞や have があれば、do は要りません。動詞句では not to go / not going になります。
  ///
  /// - 正: `She does not go.` / `She is not busy.` / `She cannot go.`
  public func negative() -> NegatedVerb<Self, Not> { NegatedVerb(content: self) }

  /// 短縮形の否定にします: She doesn't go.
  ///
  /// 短くできない所（am not, may not, not to go）では、短くしません。
  public func negative(_: Contraction) -> NegatedVerb<Self, ContractedNot> { NegatedVerb(content: self) }
}

extension VerbHeaded where Aspect == PerfectAspect {
  @available(*, unavailable, message: "完了形は1つの節に1つだけです")
  public func perfect() -> Self { self }

  @available(*, unavailable, message: "完了形は1つの節に1つだけです")
  public func perfect(_: Contraction) -> Self { self }
}

extension VerbHeaded where Polarity == Negative {
  @available(*, unavailable, message: "否定は1つの節に1つだけです")
  public func negative() -> Self { self }

  @available(*, unavailable, message: "否定は1つの節に1つだけです")
  public func negative(_: Contraction) -> Self { self }
}
