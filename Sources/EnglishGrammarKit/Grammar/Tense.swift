// 時制。副詞のように足すものではなく、動詞の形の性質です。

/// 時制か助動詞の場所に入っているもの。1つの節に1つだけです。
///
/// 1つの節で時制を持てるのは、動詞のまとまりの先頭の1語だけです。だから、時制か助動詞のどちらかを、1回だけ付けられます。
///
/// | 型 | 例 |
/// |---|---|
/// | ``UnstatedTense`` | まだ書いていない |
/// | ``Present`` / ``Past`` | She goes. / She went. |
/// | ``Modal`` | She can go. |
/// | ``Question`` | Did she go? |
/// | ``Nonfinite`` | to go / going |
///
/// - 正: `She went.` / `She can go.`
/// - 誤: `She can went.` / `She will can go.`
///
/// 用語: finiteness（定形性）。文法の用語です。finite（定形）は、ラテン語の「区切られた」から来ていて、人称や数が決まった動詞の形を指します。助動詞もここに入れたのは、このパッケージの分け方です。
///
/// 出典: [Finite verb, Wikipedia](https://en.wikipedia.org/wiki/Finite_verb)
public protocol Finiteness: Sendable {
  func _decide(_ environment: inout _GrammarEnvironment)
  func _finish(_ clause: inout _ResolvedClause, in environment: _GrammarEnvironment)
}

extension Finiteness {
  public func _decide(_ environment: inout _GrammarEnvironment) {}
  public func _finish(_ clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {}
}

/// 時制も助動詞も、まだ書いていないこと。
///
/// 文なら現在形になります。関係代名詞の節や不定詞の中では、外側の文の時制が届きます。
///
/// 用語: このパッケージの名前です。定形性（``Finiteness``）が、もう決まったかどうかを表します。
///
/// 出典: [Finite verb, Wikipedia](https://en.wikipedia.org/wiki/Finite_verb)
public struct UnstatedTense: _NoStatedTense {}

/// 時制を持たないこと。to 不定詞や動名詞になる、動詞句です: to go, going
///
/// - 誤: `to went`
///
/// 用語: nonfinite（非定形）。文法の用語です。
///
/// 出典: [Nonfinite verb, Wikipedia](https://en.wikipedia.org/wiki/Nonfinite_verb)
public struct Nonfinite: _NoStatedTense {}

/// もう決まっている時制か助動詞。2つめは付けられません。
///
/// 用語: このパッケージの名前です。定形性（``Finiteness``）が、もう決まったかどうかを表します。
///
/// 出典: [Finite verb, Wikipedia](https://en.wikipedia.org/wiki/Finite_verb)
public protocol DecidedFiniteness: Finiteness {}

/// No tense and no modal yet, so the verb can still become an infinitive.
public protocol _NoStatedTense: Finiteness {}

/// 時制。``Present`` か ``Past`` です。動詞の形を変えます。
///
/// 時制は、文に足す部品ではなく、動詞の性質です。だから ``Constituent`` でも ``Adverbial`` でもありません。
/// 未来は、動詞の形ではなく助動詞の ``Will`` で表します。
///
/// 時を表す語は時制と一緒に渡します。合わない組み合わせは書けません。
///
/// - 正: `.tense(.past(.yesterday))` → She went yesterday.
/// - 誤: `.tense(.present(.yesterday))` → She goes yesterday.
///
/// 用語: tense（時制）。文法の用語です。
///
/// 出典: [Grammatical tense, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_tense)
public protocol Tense: DecidedFiniteness {
  associatedtype Time: TimeExpression
  var _time: Time { get }
  static var _tense: _Tense { get }
}

extension Tense {
  public func _decide(_ environment: inout _GrammarEnvironment) { environment.tense = Self._tense }

  public func _finish(_ clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    _time._attach(to: &clause, in: environment)
  }
}

/// 現在形。主語が三人称単数なら、動詞に s が付きます。何も付けない節も現在形です。
///
/// - 正: She works every day.
///
///   ```swift
///   .tense(
///     .present {
///       Every {
///         Day()
///       }
///     }
///   )
///   ```
///
/// 用語: present tense（現在時制）。文法の用語です。
///
/// 出典: [Grammatical tense, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_tense)
public struct Present<Time: PresentTime>: Tense {
  public static var _tense: _Tense { .present }
  public let _time: Time

  public init(_ time: Time) where Time: Adverb { _time = time }
  public init(_ time: () -> Time) where Time: NounPhrase { _time = time() }
  public init() where Time == NoTime { _time = NoTime() }
}

/// 過去形。
///
/// - 正: She worked last night.
///
///   ```swift
///   .tense(
///     .past {
///       Last {
///         Night()
///       }
///     }
///   )
///   ```
///
/// 用語: past tense（過去時制）。文法の用語です。
///
/// 出典: [Grammatical tense, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_tense)
public struct Past<Time: PastTime>: Tense {
  public static var _tense: _Tense { .past }
  public let _time: Time

  public init(_ time: Time) where Time: Adverb { _time = time }
  public init(_ time: () -> Time) where Time: NounPhrase { _time = time() }
  public init() where Time == NoTime { _time = NoTime() }
}

// MARK: - ドットで書く形

// `.tense(.past)` は `.tense(Past())` と同じ型です。SwiftUIの `.buttonStyle(.plain)` と同じ仕組みです。

extension Tense where Self == Present<NoTime> {
  /// 現在形。`Present()` と同じです: `.tense(.present)`
  public static var present: Self { Present() }
}

extension Tense where Self == Past<NoTime> {
  /// 過去形。`Past()` と同じです: `.tense(.past)`
  public static var past: Self { Past() }
}

extension Tense {
  /// 時の副詞の付いた現在形: `.tense(.present(.today))`
  public static func present<T: PresentTime & Adverb>(_ time: T) -> Self where Self == Present<T> { Present(time) }

  /// 時を表す句の付いた現在形です。句は `{ }` の中に書きます。
  ///
  /// - 正: She works every day.
  ///
  ///   ```swift
  ///   .tense(
  ///     .present {
  ///       Every {
  ///         Day()
  ///       }
  ///     }
  ///   )
  ///   ```
  public static func present<T: PresentTime & NounPhrase>(_ time: () -> T) -> Self where Self == Present<T> { Present(time) }

  /// 時の副詞の付いた過去形: `.tense(.past(.yesterday))`
  public static func past<T: PastTime & Adverb>(_ time: T) -> Self where Self == Past<T> { Past(time) }

  /// 時を表す句の付いた過去形です。句は `{ }` の中に書きます。
  ///
  /// - 正: She worked last night.
  ///
  ///   ```swift
  ///   .tense(
  ///     .past {
  ///       Last {
  ///         Night()
  ///       }
  ///     }
  ///   )
  ///   ```
  public static func past<T: PastTime & NounPhrase>(_ time: () -> T) -> Self where Self == Past<T> { Past(time) }
}

extension VerbHeaded where Finiteness == UnstatedTense {
  /// 時制を決めます。
  ///
  /// 時制は節全体にかかります。どこで付けても、型では先頭に入ります。
  /// SwiftUIのEnvironmentのように、中にある関係代名詞の節にも届きます。
  /// 節に自分の `tense` があれば、そちらが勝ちます。
  ///
  /// ```swift
  /// She {
  ///   Leave()
  /// }
  /// .tense(.past)
  ///
  /// // SubjectPredicate<Past<NoTime>, She, …>
  ///
  /// She {
  ///   Leave()
  /// }
  /// .tense(Past())
  ///
  /// // 同じ型
  /// ```
  public func tense<T: Tense>(
    _ tense: T
  ) -> SubjectPredicate<T, Subject, Predicate, Polarity, Aspect, Saturation> {
    let structure = _structure
    return SubjectPredicate(finiteness: tense, subject: structure.subject, predicate: structure.predicate)
  }
}

extension VerbHeaded {
  /// 疑問文にしたあとで、時制を決めます。
  public func tense<T: Tense, Kind: QuestionKind>(
    _ tense: T
  ) -> SubjectPredicate<Question<Kind, T>, Subject, Predicate, Polarity, Aspect, Saturation>
  where Finiteness == Question<Kind, UnstatedTense> {
    let structure = _structure
    return SubjectPredicate(
      finiteness: Question(base: tense), subject: structure.subject, predicate: structure.predicate)
  }
}

extension VerbHeaded where Finiteness: DecidedFiniteness {
  @available(*, unavailable, message: "時制か助動詞が、もう決まっています。助動詞の後ろは原形です。時制は1つの節に1回だけ付けます")
  public func tense<T: Tense>(_ tense: T) -> Self { self }
}

extension VerbHeaded where Finiteness == Nonfinite {
  @available(*, unavailable, message: "to 不定詞、動名詞、原形不定詞に時制は付きません。時制は、主語のある節に付けます")
  public func tense<T: Tense>(_ tense: T) -> Self { self }
}

// MARK: - 時を表す語句

/// 時を表す語句。副詞の働きをします: yesterday, every day, last night
///
/// yesterday は1語の副詞です。every day や last night は、名詞句が副詞の働きをしている形です（副詞的目的格）。
/// どの時制と使えるかは、``PresentTime`` と ``PastTime`` への準拠で決まります。
///
/// ```swift
/// struct Tonight: Adverb, PresentTime, PastTime { static let text = "tonight" }
/// ```
///
/// 用語: このパッケージの名前です。時を表す語句と、時制の組み合わせの規則をもとにしています。
///
/// 出典: [When (time and dates), British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/when-time-dates)、[Present perfect, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/present-perfect?page=25)
public protocol TimeExpression: Adverbial {}

extension TimeExpression where Self: Adverb {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.time(ResolvedAdverb(Self.text)))
  }
}

/// 現在形と一緒に使える、時を表す語句: every day, today
///
/// - 正: `She works every day.`
/// - 誤: `She works yesterday.`
///
/// 用語: このパッケージの名前です。時を表す語句と、時制の組み合わせの規則をもとにしています。
///
/// 出典: [When (time and dates), British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/when-time-dates)、[Present perfect, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/present-perfect?page=25)
public protocol PresentTime: TimeExpression {}

/// 過去形と一緒に使える、時を表す語句: yesterday, last night
///
/// - 正: `She worked last night.`
///
/// 用語: このパッケージの名前です。時を表す語句と、時制の組み合わせの規則をもとにしています。
///
/// 出典: [When (time and dates), British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/when-time-dates)、[Present perfect, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/present-perfect?page=25)
public protocol PastTime: TimeExpression {}

/// 時を表す語句を付けないこと。
///
/// 用語: このパッケージの名前です。時を表す語句と、時制の組み合わせの規則をもとにしています。
///
/// 出典: [When (time and dates), British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/when-time-dates)、[Present perfect, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/present-perfect?page=25)
public struct NoTime: PresentTime, PastTime {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {}
}
