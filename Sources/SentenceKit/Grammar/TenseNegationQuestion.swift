// MARK: - 時制

/// 時制。``Present`` か ``Past`` です。
///
/// 時を表す語は時制と一緒に渡します。合わない組み合わせは書けません。
///
/// - 正: `.tense(Past(Yesterday()))` → She went yesterday.
/// - 誤: `.tense(Present(Yesterday()))` → She goes yesterday.
public protocol Tense: ClauseModifier {
  var _tense: _ResolvedTense { get }
}

extension Tense {
  public func _update(_ environment: inout _GrammarEnvironment) {
    environment.tense = _tense
    environment.modal = nil
  }
}

/// 現在形。主語が三人称単数なら、動詞に s が付きます。何も付けない節も現在形です。
///
/// - 正: `She works every day.` ← `.tense(Present(EveryDay()))`
public struct Present<Time: PresentTime>: Tense {
  public init(_ time: Time) {}
  public init() where Time == NoTime {}
  public var _tense: _ResolvedTense { _ResolvedTense(base: .present, time: Time.text) }
}

/// 過去形。
///
/// - 正: `She worked last night.` ← `.tense(Past(LastNight()))`
public struct Past<Time: PastTime>: Tense {
  public init(_ time: Time) {}
  public init() where Time == NoTime {}
  public var _tense: _ResolvedTense { _ResolvedTense(base: .past, time: Time.text) }
}

/// 時を表す語。どの時制と使えるかは、``PresentTime`` と ``PastTime`` への準拠で決まります。
public protocol TimeExpression: Sendable {
  static var text: String? { get }
}

/// 現在形と一緒に使える、時を表す語: every day, today
///
/// - 正: `She works every day.`
/// - 誤: `She works yesterday.`
public protocol PresentTime: TimeExpression {}

/// 過去形と一緒に使える、時を表す語: yesterday, last night
///
/// - 正: `She worked last night.`
public protocol PastTime: TimeExpression {}

/// 時を表す語を付けないこと。
public struct NoTime: PresentTime, PastTime {
  public static let text: String? = nil
}

/// 時制を決められる節。主語があって、助動詞がまだない節です。
///
/// - 正: `She went home.`
/// - 誤: `She can went home.` / `to went home`
public protocol TakesTense: Saturation {}

extension Complete: TakesTense {}
extension Question: TakesTense {}
extension MissingSubject: TakesTense {}
extension MissingObject: TakesTense {}
extension MissingComplement: TakesTense {}

@available(*, unavailable, message: "助動詞の後ろは原形です。時制は付きません")
extension AfterModal: TakesTense {}

@available(*, unavailable, message: "to 不定詞、動名詞、原形不定詞に時制は付きません。時制は外側の文に付けます")
extension Subjectless: TakesTense {}

@available(*, unavailable, message: "to 不定詞、動名詞、原形不定詞に時制は付きません。時制は外側の文に付けます")
extension SubjectlessPerfect: TakesTense {}

extension Clause where Saturation: TakesTense {
  /// 時制を決めます。
  ///
  /// SwiftUIのEnvironmentのように、中にある関係代名詞の節にも届きます。
  /// 節に自分の `tense` があれば、そちらが勝ちます。
  public func tense<T: Tense>(_ tense: T) -> ModifiedClause<Self, T> { modified(tense) }
}

// MARK: - 否定

/// 短縮形で書くことを表します: don't, you've
public enum Contraction: Sendable { case contracted }

/// 否定の not: does **not** go
public struct Not: ClauseModifier {
  public func _update(_ environment: inout _GrammarEnvironment) { environment.polarity = .negative(.full) }
}

/// 短縮した否定: does**n't** go
public struct ContractedNot: ClauseModifier {
  public func _update(_ environment: inout _GrammarEnvironment) { environment.polarity = .negative(.contracted) }
}

extension Clause {
  /// 否定文にします。be 以外の動詞には do / does / did が付き、動詞は原形に戻ります。
  ///
  /// 助動詞や have があれば、do は要りません。主語のない節では not to go / not going になります。
  ///
  /// - 正: `She does not go.` / `She is not busy.` / `She cannot go.`
  public func negative() -> ModifiedClause<Self, Not> { modified(Not()) }

  /// 短縮形の否定文にします: She doesn't go.
  ///
  /// 短くできない所（am not, may not, not to go）では、短くしません。
  public func negative(_: Contraction) -> ModifiedClause<Self, ContractedNot> { modified(ContractedNot()) }
}

// MARK: - 疑問文

/// Yes / No で答える疑問文: Does she go?
public struct YesNoQuestion<Content: Clause>: _PrimitiveClause where Content.Saturation: Statement {
  public typealias Head = Content.Head
  public typealias Saturation = Question

  let content: Content

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    content._resolve(in: environment.question(.yesNoQuestion))
  }
}

extension Clause where Saturation: Statement {
  /// Yes / No で答える疑問文にします。
  ///
  /// 文になれる節だけが対象です。関係代名詞の節の中は、疑問文の語順になりません。
  ///
  /// - 正: `Does she go?` / `Is she busy?`
  /// - 誤: `the phone that did he leave`
  public func question() -> YesNoQuestion<Self> { YesNoQuestion(content: self) }
}

extension Clause where Saturation: Incomplete {
  @available(*, unavailable, message: "関係代名詞の節や疑問詞の中は、疑問文の語順になりません")
  public func question() -> Self { self }
}

/// what で尋ねる疑問文。
///
/// 関係代名詞の節と同じく、尋ねるものが抜けた節を渡します。尋ねているのは「何か」（``Something``）です。
///
/// - 正: `What did she pick up?` ← `What { PickUp(subject: She(), object: $0) }`
/// - 誤: `What did she pick up it?` → 空いた場所がない
public struct What<Content: Clause>: _PrimitiveClause {
  public typealias Head = Content.Head
  public typealias Saturation = Question

  let content: Content

  public init(_ content: (Gap<Something>) -> Content)
  where Content.Saturation: Incomplete, Content.Saturation.Missing == Something {
    self.content = content(Gap())
  }

  @available(*, unavailable, message: "節に空いた場所がありません。What did she pick up it? のように、二重に書いていませんか")
  public init(_ content: (Gap<Something>) -> Content) where Content.Saturation: Statement { fatalError() }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    content._resolve(in: environment.question(.question(word: "what")))
  }
}

/// who で尋ねる疑問文。
///
/// 主語を尋ねるときは、do を使わず語順もそのままです。尋ねているのは「だれか」（``Someone``）です。
///
/// - 正: `Who picked it up?` / `Who did she see?`
/// - 誤: `Who did pick it up?`（強調でなければ did は要らない）
public struct Who<Content: Clause>: _PrimitiveClause {
  public typealias Head = Content.Head
  public typealias Saturation = Question

  let content: Content

  public init(_ content: (Gap<Someone>) -> Content)
  where Content.Saturation: Incomplete, Content.Saturation.Missing == Someone {
    self.content = content(Gap())
  }

  @available(*, unavailable, message: "節に空いた場所がありません。Who did she see him? のように、二重に書いていませんか")
  public init(_ content: (Gap<Someone>) -> Content) where Content.Saturation: Statement { fatalError() }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    content._resolve(in: environment.question(.question(word: "who")))
  }
}
