/// 時制。
///
/// 時を表す語は時制と一緒に渡します。合わない組み合わせは書けません。
///
/// - 正: `.tense(.past(.yesterday))` → She went yesterday.
/// - 誤: `.tense(.present(.yesterday))` → She goes yesterday.
public struct Tense: Sendable, Hashable {
  enum Base: Sendable, Hashable { case present, past }

  var base: Base
  var time: String?

  /// 現在形。主語が三人称単数なら、動詞に s が付きます。
  public static let present = Tense(base: .present, time: nil)
  /// 過去形。
  public static let past = Tense(base: .past, time: nil)

  public static func present(_ time: PresentTime) -> Tense { Tense(base: .present, time: time.text) }
  public static func past(_ time: PastTime) -> Tense { Tense(base: .past, time: time.text) }
}

/// 現在形と一緒に使える、時を表す語: every day, today
///
/// - 正: `She works every day.`
/// - 誤: `She works yesterday.`
public struct PresentTime: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }
}

/// 過去形と一緒に使える、時を表す語: yesterday, last night
///
/// - 正: `She worked last night.`
public struct PastTime: Sendable, Hashable {
  let text: String
  public init(_ text: String) { self.text = text }
}

/// 否定の書き方。
public enum NegationStyle: Sendable, Hashable {
  /// did not
  case full
  /// didn't
  case contracted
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
extension WithModal: TakesTense {}

@available(*, unavailable, message: "to 不定詞、動名詞、原形不定詞に時制は付きません。時制は外側の文に付けます")
extension Subjectless: TakesTense {}

extension Clause where Saturation: TakesTense {
  /// 時制を決めます。
  ///
  /// SwiftUIのEnvironmentのように、中にある関係代名詞の節にも届きます。
  /// 節に自分の `tense` があれば、そちらが勝ちます。
  public func tense(_ tense: Tense) -> some Clause<Head, Saturation> {
    environment {
      $0.tense = tense
      $0.modal = nil
    }
  }
}

extension Clause {
  /// 否定文にします。be 以外の動詞には do / does / did が付き、動詞は原形に戻ります。
  ///
  /// 助動詞や have があれば、do は要りません。主語のない節では not to go / not going になります。
  ///
  /// - 正: `She does not go.` / `She is not busy.` / `She cannot go.`
  public func negative(_ style: NegationStyle = .full) -> some Clause<Head, Saturation> {
    environment { $0.polarity = .negative(style) }
  }
}

extension Clause where Saturation: Statement {
  /// Yes / No で答える疑問文にします。
  ///
  /// 文になれる節だけが対象です。関係代名詞の節の中は、疑問文の語順になりません。
  ///
  /// - 正: `Does she go?` / `Is she busy?`
  /// - 誤: `the phone that did he leave`
  public func question() -> some Clause<Head, Question> {
    QuestionClause(content: self, mood: .yesNoQuestion)
  }
}

extension Clause where Saturation: Incomplete {
  @available(*, unavailable, message: "関係代名詞の節や疑問詞の中は、疑問文の語順になりません")
  public func question() -> some Clause<Head, Saturation> { self }
}

// MARK: - 疑問詞

/// what で尋ねる疑問文。
///
/// 関係代名詞の節と同じく、尋ねるものが抜けた節を渡します。
///
/// - 正: `What did she pick up?` ← `What { PickUp(subject: she, object: $0) }`
/// - 誤: `What did she pick up it?` → 空いた場所がない
public struct What<Content: Clause>: Clause {
  let content: Content

  public init(_ content: (Gap<Something>) -> Content)
  where Content.Saturation: Incomplete, Content.Saturation.Missing == Something {
    self.content = content(Gap())
  }

  @available(*, unavailable, message: "節に空いた場所がありません。What did she pick up it? のように、二重に書いていませんか")
  public init(_ content: (Gap<Something>) -> Content) where Content.Saturation: Statement { fatalError() }

  public var body: some Clause<Content.Head, Question> {
    QuestionClause(content: content, mood: .question(word: "what"))
  }
}

/// who で尋ねる疑問文。
///
/// 主語を尋ねるときは、do を使わず語順もそのままです。
///
/// - 正: `Who picked it up?` / `Who did she see?`
/// - 誤: `Who did pick it up?`（強調でなければ did は要らない）
public struct Who<Content: Clause>: Clause {
  let content: Content

  public init(_ content: (Gap<Someone>) -> Content)
  where Content.Saturation: Incomplete, Content.Saturation.Missing == Someone {
    self.content = content(Gap())
  }

  @available(*, unavailable, message: "節に空いた場所がありません。Who did she see him? のように、二重に書いていませんか")
  public init(_ content: (Gap<Someone>) -> Content) where Content.Saturation: Statement { fatalError() }

  public var body: some Clause<Content.Head, Question> {
    QuestionClause(content: content, mood: .question(word: "who"))
  }
}

/// what が尋ねるもの。
public enum Something: Antecedent {
  public typealias Number = Singular
  public typealias Referent = Thing
}

/// who が尋ねる人。
public enum Someone: Antecedent {
  public typealias Number = Singular
  public typealias Referent = Person
}
