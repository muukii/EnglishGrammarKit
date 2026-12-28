// 助動詞と現在完了。
//
// 動詞のまとまりでは、先頭の1語だけが時制を持ちます。並ぶ順番は決まっていて、runtimeが並べます。
//
//     助動詞 + have + 動詞     can have bought
//
// 書く順番は自由です。.modal(Can()).perfect() でも .perfect().modal(Can()) でも同じ文になります。

// MARK: - 助動詞

/// 助動詞: can, will, should
///
/// 後ろは原形です。三単現の s も、do も付きません。
///
/// - 正: `She can go.` / `Can she go?` / `She cannot go.`
/// - 誤: `She can goes.` / `Does she can go?`
///
/// 助動詞は数が決まっていて増えないので、自分では足せません。
public protocol Modal: Sendable {
  static var _forms: _ModalForms { get }
}

/// 助動詞を付けた節: She **can** go.
public struct ModalClause<Content: Clause, M: Modal>: _PrimitiveClause {
  public typealias Head = Content.Head
  public typealias Saturation = AfterModal<Content.Saturation>

  let content: Content

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    environment.modal = M._forms
    return content._resolve(in: environment)
  }
}

/// 助動詞が付いた節。`Base` は、付く前の節です。
///
/// 動詞はもう原形に決まっているので、時制も2つめの助動詞も付きません。
///
/// - 正: `She can go.`
/// - 誤: `She can went.` / `She will can go.` → She will be able to go.
public enum AfterModal<Base: Saturation>: Saturation {}

extension AfterModal: HasSubject where Base: HasSubject {}
extension AfterModal: Sentence where Base: Sentence {}
extension AfterModal: Statement where Base: Statement {}
extension AfterModal: Incomplete where Base: Incomplete {
  public typealias Missing = Base.Missing
}
extension AfterModal: AllowsOmittedPronoun where Base: AllowsOmittedPronoun {}

/// 助動詞を付けられる節。主語があって、助動詞がまだない節です。
///
/// - 正: `She can go.`
/// - 誤: `She will can go.` / `to can go`
public protocol TakesModal: Saturation {}

extension Complete: TakesModal {}
extension Question: TakesModal {}
extension MissingSubject: TakesModal {}
extension MissingObject: TakesModal {}
extension MissingComplement: TakesModal {}

@available(*, unavailable, message: "助動詞は1つの節に1つだけです。will can ではなく will be able to とします")
extension AfterModal: TakesModal {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に助動詞は置けません。to can ではなく to be able to とします")
extension Subjectless: TakesModal {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に助動詞は置けません。to can ではなく to be able to とします")
extension SubjectlessPerfect: TakesModal {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に助動詞は置けません。to can ではなく to be able to とします")
extension AfterModal: Nonfinite {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に助動詞は置けません。to can ではなく to be able to とします")
extension AfterModal: PlainForm {}

extension Clause where Saturation: TakesModal {
  /// 助動詞を付けます。動詞は原形になります。
  ///
  /// 時制と同じ場所に入るので、中にある関係代名詞の節には届きません。
  public func modal<M: Modal>(_ modal: M) -> ModalClause<Self, M> { ModalClause(content: self) }
}

// MARK: - 完了形

/// 完了形の have: you **have** bought
public struct Have: ClauseModifier {
  public func _update(_ environment: inout _GrammarEnvironment) { environment.perfect = .full }
}

/// 短縮した have: you**'ve** bought
public struct ContractedHave: ClauseModifier {
  public func _update(_ environment: inout _GrammarEnvironment) { environment.perfect = .contracted }
}

extension Clause where Saturation: HasSubject {
  /// 完了形にします。have + 過去分詞です。
  ///
  /// 現在完了は、過去のことを今とつなげて言います。いつのことかを言うときは、過去形にします。
  ///
  /// - 正: `She has bought a gift.` / `She bought a gift yesterday.`
  /// - 誤: `She has bought a gift yesterday.`
  ///
  /// `.tense(Past())` と合わせると過去完了（had bought）に、助動詞と合わせると can have bought になります。
  public func perfect() -> ModifiedClause<Self, Have> { modified(Have()) }

  /// 短縮形の have で、完了形にします: You've bought a gift.
  ///
  /// 短くするのは人称代名詞の後ろだけです。ほかの所では、短くしません。
  public func perfect(_: Contraction) -> ModifiedClause<Self, ContractedHave> { modified(ContractedHave()) }
}

/// 主語のない節の完了形: **having** seen her
public struct PerfectSubjectlessClause<Content: Clause>: _PrimitiveClause where Content.Saturation == Subjectless {
  public typealias Head = Content.Head
  public typealias Saturation = SubjectlessPerfect

  let content: Content

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    environment.perfect = .full
    return content._resolve(in: environment)
  }
}

extension Clause where Saturation == Subjectless {
  /// 完了形にします。文の動詞よりも前のことを表します。
  ///
  /// - 正: `Having seen her is great.` ← `Gerund(See(object: She()).perfect())`
  public func perfect() -> PerfectSubjectlessClause<Self> { PerfectSubjectlessClause(content: self) }
}
