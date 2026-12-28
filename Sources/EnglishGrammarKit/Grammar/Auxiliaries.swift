// 助動詞、完了形、否定。時制と同じく、動詞のまとまりの形を変えます。
//
// 動詞のまとまりでは、先頭の1語だけが時制を持ちます。並ぶ順番は決まっていて、runtimeが並べます。
//
//     助動詞 + have + 動詞     can have bought
//
// 書く順番は自由です。.modal(Can()).perfect() でも .perfect().modal(Can()) でも、同じ文になり、同じ型になります。

// MARK: - 助動詞

/// 助動詞。動詞の前に1つだけ付き、後ろの動詞は原形になります。
///
/// 時制と同じ場所を取り合うので、型でも時制と同じ場所（``Finiteness``）に入ります。
/// 主語が三人称単数でも s は付きません。疑問文や否定文に do も要りません。
///
/// - 正: `She can go.` / `Can she go?` / `She cannot go.`
/// - 誤: `She can goes.` / `She can went.` / `Does she can go?`
public protocol Modal: Word, DecidedFiniteness {
  static var _forms: _ModalForms { get }
}

extension Modal {
  public func _decide(_ environment: inout _GrammarEnvironment) { environment.modal = Self._forms }
}

extension VerbHeaded where Finiteness == UnstatedTense {
  /// 助動詞を付けます。
  ///
  /// - 正: `She().predicate(Go()).modal(Can())` → She can go.
  public func modal<M: Modal>(
    _ modal: M
  ) -> SubjectPredicate<M, Subject, Predicate, Polarity, Aspect, Saturation> {
    let structure = _structure
    return SubjectPredicate(finiteness: modal, subject: structure.subject, predicate: structure.predicate)
  }
}

extension VerbHeaded {
  /// 疑問文にしたあとで、助動詞を付けます。
  public func modal<M: Modal, Kind: QuestionKind>(
    _ modal: M
  ) -> SubjectPredicate<Question<Kind, M>, Subject, Predicate, Polarity, Aspect, Saturation>
  where Finiteness == Question<Kind, UnstatedTense> {
    let structure = _structure
    return SubjectPredicate(
      finiteness: Question(base: modal), subject: structure.subject, predicate: structure.predicate)
  }
}

extension VerbHeaded where Finiteness: DecidedFiniteness {
  @available(*, unavailable, message: "時制か助動詞が、もう決まっています。助動詞は1つの節に1つだけです。will can ではなく will be able to とします")
  public func modal<M: Modal>(_ modal: M) -> Self { self }
}

extension VerbHeaded where Finiteness == Nonfinite {
  @available(*, unavailable, message: "to 不定詞や動名詞の中に、助動詞は置けません。to can ではなく to be able to とします")
  public func modal<M: Modal>(_ modal: M) -> Self { self }
}

// MARK: - 完了形

/// 短縮形で書くことを表します: don't, you've
public enum Contraction: Sendable { case contracted }

/// 動詞の相。完了形にしていないか（``SimpleAspect``）、したか（``PerfectAspect``）です。
///
/// - 正: `She has gone.`
/// - 誤: `She has has gone.` → 完了形は1回だけ
public protocol Aspect: Sendable {
  static func _decide(_ environment: inout _GrammarEnvironment)
}

/// 完了形にしていないこと: She buys it.
public enum SimpleAspect: Aspect {
  public static func _decide(_ environment: inout _GrammarEnvironment) {}
}

/// 完了形: She **has bought** it.
///
/// 現在完了は、過去のことが今につながっていることを表します。いつのことかを言うときは、過去形にします。
///
/// - 正: `She has bought it.` / `She bought it yesterday.`
/// - 誤: `She has bought it yesterday.`
public enum PerfectAspect<Auxiliary: PerfectAuxiliary>: _IsPerfect {
  public static func _decide(_ environment: inout _GrammarEnvironment) { environment.perfect = Auxiliary._style }
}

/// The perfect with any auxiliary. The unavailable overloads use it.
public protocol _IsPerfect: Aspect {}

/// 完了形を作る have。後ろの動詞は過去分詞になります。
public protocol PerfectAuxiliary: Word {
  static var _style: _HaveStyle { get }
}

/// 完了形の have: She **has** bought it.
public enum Have: PerfectAuxiliary { public static let _style = _HaveStyle.full }
/// 短縮した have: you**'ve** bought it
public enum ContractedHave: PerfectAuxiliary { public static let _style = _HaveStyle.contracted }

extension VerbHeaded {
  fileprivate func withAspect<A: EnglishGrammarKit.Aspect>() -> SubjectPredicate<Finiteness, Subject, Predicate, Polarity, A, Saturation> {
    let structure = _structure
    return SubjectPredicate(
      finiteness: structure.finiteness, subject: structure.subject, predicate: structure.predicate)
  }
}

extension VerbHeaded where Aspect == SimpleAspect {
  /// 完了形にします: She has bought it. / having bought it
  ///
  /// 過去形にすると had bought、助動詞を付けると can have bought になります。
  public func perfect() -> SubjectPredicate<Finiteness, Subject, Predicate, Polarity, PerfectAspect<Have>, Saturation> {
    withAspect()
  }
}

extension VerbHeaded where Aspect == SimpleAspect, Saturation: HasSubject {
  /// 短縮形の完了形にします: you've bought it
  ///
  /// 短くするのは、人称代名詞のすぐ後ろだけです。ほかの所では短くしません。
  public func perfect(
    _: Contraction
  ) -> SubjectPredicate<Finiteness, Subject, Predicate, Polarity, PerfectAspect<ContractedHave>, Saturation> {
    withAspect()
  }
}

// MARK: - 否定

/// 極性。肯定（``Affirmative``）か、否定（``Negative``）かです。
///
/// - 正: `She does not go.`
/// - 誤: `She does not not go.` → 否定は1回だけ
public protocol Polarity: Sendable {
  static func _decide(_ environment: inout _GrammarEnvironment)
}

/// 肯定: She goes.
public enum Affirmative: Polarity {
  public static func _decide(_ environment: inout _GrammarEnvironment) {}
}

/// 否定: She **does not** go.
///
/// be 以外の動詞には do / does / did が付き、動詞は原形に戻ります。
public enum Negative<N: Negation>: _IsNegative {
  public static func _decide(_ environment: inout _GrammarEnvironment) { environment.polarity = N._polarity }
}

/// A negative with any "not". The unavailable overloads use it.
public protocol _IsNegative: Polarity {}

/// 否定の not。
public protocol Negation: Word {
  static var _polarity: _Polarity { get }
}

/// 否定の not: does **not** go
public enum Not: Negation { public static let _polarity = _Polarity.negative(.full) }
/// 短縮した否定: does**n't** go
public enum ContractedNot: Negation { public static let _polarity = _Polarity.negative(.contracted) }

extension VerbHeaded {
  fileprivate func withPolarity<P: EnglishGrammarKit.Polarity>()
    -> SubjectPredicate<Finiteness, Subject, Predicate, P, Aspect, Saturation>
  {
    let structure = _structure
    return SubjectPredicate(
      finiteness: structure.finiteness, subject: structure.subject, predicate: structure.predicate)
  }
}

extension VerbHeaded where Polarity == Affirmative {
  /// 否定にします。
  ///
  /// 助動詞や have があれば、do は要りません。動詞句では not to go / not going になります。
  ///
  /// - 正: `She does not go.` / `She is not busy.` / `She cannot go.`
  public func negative() -> SubjectPredicate<Finiteness, Subject, Predicate, Negative<Not>, Aspect, Saturation> {
    withPolarity()
  }

  /// 短縮形の否定にします: She doesn't go.
  ///
  /// 短くできない所（am not, may not, not to go）では、短くしません。
  public func negative(
    _: Contraction
  ) -> SubjectPredicate<Finiteness, Subject, Predicate, Negative<ContractedNot>, Aspect, Saturation> {
    withPolarity()
  }
}

// MARK: - 主語のない動詞句に、短縮形は付けられない

extension VerbHeaded where Aspect == SimpleAspect, Saturation: LacksSubject {
  @available(*, unavailable, message: "短縮形の 've や 's は主語に付きます。You().predicate(…) のあとに .perfect(.contracted) を書きます")
  public func perfect(_: Contraction) -> Self { self }
}

// MARK: - 2回は付けられない

extension VerbHeaded where Aspect: _IsPerfect {
  @available(*, unavailable, message: "完了形は1つの節に1つだけです")
  public func perfect() -> Self { self }
  @available(*, unavailable, message: "完了形は1つの節に1つだけです")
  public func perfect(_: Contraction) -> Self { self }
}

extension VerbHeaded where Polarity: _IsNegative {
  @available(*, unavailable, message: "否定は1つの節に1つだけです")
  public func negative() -> Self { self }
  @available(*, unavailable, message: "否定は1つの節に1つだけです")
  public func negative(_: Contraction) -> Self { self }
}

// `some Clause<EatVerb, Complete>` のように中身が隠れると、もう付いているかどうかが分かりません。
extension VerbHeaded {
  @available(*, unavailable, message: "完了形がもう付いているか、この型からは分かりません。some PlainClause<…> と書くと、付いていないことが伝わります")
  public func perfect() -> Self { self }
  @available(*, unavailable, message: "否定がもう付いているか、この型からは分かりません。some PlainClause<…> と書くと、付いていないことが伝わります")
  public func negative() -> Self { self }
  @available(*, unavailable, message: "否定がもう付いているか、この型からは分かりません。some PlainClause<…> と書くと、付いていないことが伝わります")
  public func negative(_: Contraction) -> Self { self }
  @available(*, unavailable, message: "時制がもう付いているか、この型からは分かりません。some PlainClause<…> と書くと、付いていないことが伝わります")
  public func tense<T: Tense>(_ tense: T) -> Self { self }
  @available(*, unavailable, message: "時制か助動詞がもう付いているか、この型からは分かりません。some PlainClause<…> と書くと、付いていないことが伝わります")
  public func modal<M: Modal>(_ modal: M) -> Self { self }
}
