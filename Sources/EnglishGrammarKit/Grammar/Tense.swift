// 時制。副詞のように足すものではなく、動詞の形の性質です。

/// 時制。``Present`` か ``Past`` です。動詞の形を変えます。
///
/// 時制は、文に足す部品ではなく、動詞の性質です。だから ``Constituent`` でも ``Adverbial`` でもありません。
/// 未来は、動詞の形ではなく助動詞の ``Will`` で表します。
///
/// 時を表す語は時制と一緒に渡します。合わない組み合わせは書けません。
///
/// - 正: `.tense(Past(Yesterday()))` → She went yesterday.
/// - 誤: `.tense(Present(Yesterday()))` → She goes yesterday.
public protocol Tense: Sendable {
  associatedtype Time: TimeExpression
  var _time: Time { get }
  static var _tense: _Tense { get }
}

/// 現在形。主語が三人称単数なら、動詞に s が付きます。何も付けない節も現在形です。
///
/// - 正: `She works every day.` ← `.tense(Present(EveryDay()))`
public struct Present<Time: PresentTime>: Tense {
  public static var _tense: _Tense { .present }
  public let _time: Time

  public init(_ time: Time) { _time = time }
  public init() where Time == NoTime { _time = NoTime() }
}

/// 過去形。
///
/// - 正: `She worked last night.` ← `.tense(Past(LastNight()))`
public struct Past<Time: PastTime>: Tense {
  public static var _tense: _Tense { .past }
  public let _time: Time

  public init(_ time: Time) { _time = time }
  public init() where Time == NoTime { _time = NoTime() }
}

/// 時制が決まった形: She **left**.
///
/// ```swift
/// Leave(subject: She()).tense(Past())
/// // TensedVerb<VerbFrame<LeaveVerb, SV<She>, Complete>, Past<NoTime>>
/// ```
public struct TensedVerb<Content: VerbHeaded, T: Tense>: _PrimitiveVerbHeaded {
  public typealias Aspect = Content.Aspect
  public typealias Polarity = Content.Polarity
  public typealias Head = Content.Head
  public typealias Saturation = Finite<Content.Saturation>

  let content: Content
  let tense: T

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    environment.tense = T._tense
    var clause = content._resolve(in: environment)
    tense._time._attach(to: &clause, in: environment)
    return clause
  }
}

extension TensedVerb: Clause where Content.Saturation: HasSubject {}
extension TensedVerb: Sentence where Content.Saturation: Independent {}

@available(*, unavailable, message: "to 不定詞、動名詞、原形不定詞に時制は付きません。時制は外側の文に付けます")
extension TensedVerb: VerbPhrase, Phrase where Content.Saturation: Nonfinite {}

/// 時制を決められる状態。主語があって、時制も助動詞もまだない節です。
///
/// - 正: `She went home.`
/// - 誤: `She can went home.` / `to went home`
public protocol TakesTense: Saturation {}

extension Complete: TakesTense {}
extension Question: TakesTense where Base: TakesTense {}
extension MissingSubject: TakesTense {}
extension MissingObject: TakesTense {}
extension MissingComplement: TakesTense {}
extension MissingPrepositionObject: TakesTense where Base: TakesTense {}

@available(*, unavailable, message: "時制か助動詞が、もう決まっています。助動詞の後ろは原形です。時制は1つの節に1回だけ付けます")
extension Finite: TakesTense {}

@available(*, unavailable, message: "to 不定詞、動名詞、原形不定詞に時制は付きません。時制は外側の文に付けます")
extension Subjectless: TakesTense {}

@available(*, unavailable, message: "to 不定詞、動名詞、原形不定詞に時制は付きません。時制は外側の文に付けます")
extension SubjectlessPerfect: TakesTense {}

extension VerbHeaded where Saturation: TakesTense {
  /// 時制を決めます。
  ///
  /// SwiftUIのEnvironmentのように、中にある関係代名詞の節にも届きます。
  /// 節に自分の `tense` があれば、そちらが勝ちます。
  public func tense<T: Tense>(_ tense: T) -> TensedVerb<Self, T> { TensedVerb(content: self, tense: tense) }
}

// MARK: - 時を表す語句

/// 時を表す語句。副詞の働きをします: yesterday, every day, last night
///
/// yesterday は副詞、last night は名詞句の形ですが、文の中での働きは同じです。
/// どの時制と使えるかは、``PresentTime`` と ``PastTime`` への準拠で決まります。
public protocol TimeExpression: Adverbial {
  static var text: String { get }
}

extension TimeExpression {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.time(Self.text))
  }
}

/// 現在形と一緒に使える、時を表す語句: every day, today
///
/// - 正: `She works every day.`
/// - 誤: `She works yesterday.`
public protocol PresentTime: TimeExpression {}

/// 過去形と一緒に使える、時を表す語句: yesterday, last night
///
/// - 正: `She worked last night.`
public protocol PastTime: TimeExpression {}

/// 時を表す語句を付けないこと。
public struct NoTime: PresentTime, PastTime {
  public static let text = ""
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {}
}
