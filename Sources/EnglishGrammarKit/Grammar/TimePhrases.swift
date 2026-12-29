// 時を表す名詞句。限定詞と名詞から組み立てます。
//
//     // every day
//     Every {
//       Day()
//     }
//
//     // last night
//     Last {
//       Night()
//     }
//
//     // this morning
//     This {
//       Morning()
//     }
//
// 形はふつうの名詞句なので、主語にもなれます: Last night was great.
// 時を表す名詞に last / this / every が付いたときだけ、前置詞なしで副詞の働きもします: She left last night.

/// 時を表す名詞。名詞句になると、副詞の働きもできます: day, week, morning
///
/// - 正: `She works every day.`
/// - 誤: `She works every phone.` → phone は時を表さない
///
/// 用語: このパッケージの名前です。時を表す名詞句だけが、前置詞なしで副詞の働きをする、という規則をもとにしています。
///
/// 出典: [Adverbials, A Concise Guide to English Grammar](https://phil-a-sophist.github.io/concise-guide-english-grammar/ch-12-adverbials-sec-126.html)
public protocol RefersToTime: NounHeaded where Referent == Thing {}

/// last と一緒に使って、「昨夜」「先週」のように言える名詞: night, week, month, year
///
/// - 正: `last night` / `last week`
/// - 誤: `last day` / `last morning` → yesterday / yesterday morning
///
/// 用語: このパッケージの名前です。last や every、this の付いた時の句には前置詞が付かない、という規則をもとにしています。学校文法では、副詞的目的格と呼びます（日本語の名前は未確認です）。
///
/// 出典: [When (time and dates), British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/when-time-dates)、[Adverbials, A Concise Guide to English Grammar](https://phil-a-sophist.github.io/concise-guide-english-grammar/ch-12-adverbials-sec-126.html)
public protocol TakesLast: RefersToTime {}

@available(*, unavailable, message: "last day とは言いません。「昨日」は yesterday です: .past(.yesterday)")
extension Day: TakesLast {}

@available(*, unavailable, message: "last morning とは言いません。「昨日の朝」は yesterday morning です")
extension Morning: TakesLast {}

extension ModifiedNoun: RefersToTime where Content: RefersToTime {}
extension ModifiedNoun: TakesLast where Content: TakesLast {}

// MARK: - 副詞の働き

/// 時を表す名詞に付いて、前置詞なしで副詞の働きをさせる限定詞: every, last, this
///
/// - 正: `She left last night.`
/// - 誤: `She left the night.` → the には前置詞が要る: in the night
///
/// 用語: このパッケージの名前です。last や every、this の付いた時の句には前置詞が付かない、という規則をもとにしています。学校文法では、副詞的目的格と呼びます（日本語の名前は未確認です）。
///
/// 出典: [When (time and dates), British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/when-time-dates)、[Adverbials, A Concise Guide to English Grammar](https://phil-a-sophist.github.io/concise-guide-english-grammar/ch-12-adverbials-sec-126.html)
public protocol TimeDeterminer: Determiner {}

extension Every: TimeDeterminer {}
extension Last: TimeDeterminer {}
extension This: TimeDeterminer {}

@available(*, unavailable, message: "the が付いた名詞句は、そのままでは時を表す副詞の働きをしません。前置詞を付けます: .in { The { Morning() } }")
extension The: TimeDeterminer {}
@available(*, unavailable, message: "a が付いた名詞句は、そのままでは「いつ」を表しません。every か last か this を使います")
extension IndefiniteArticle: TimeDeterminer {}

/// Determiners whose time can go with the present: "every day", "this week".
public protocol _PresentTimeDeterminer: TimeDeterminer {}
extension Every: _PresentTimeDeterminer {}
extension This: _PresentTimeDeterminer {}
@available(*, unavailable, message: "last が付いた時は、過去形と一緒に使います: .past { Last { Night() } }")
extension Last: _PresentTimeDeterminer {}

// 名詞句のまま、副詞の働きが加わります。
extension DeterminedNoun: Adverbial, TimeExpression, PastTime where Content: RefersToTime, D: TimeDeterminer {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.timePhrase(_resolve(in: environment.argument(.objective))))
  }
}

extension DeterminedNoun: PresentTime where Content: RefersToTime, D: _PresentTimeDeterminer {}

// MARK: - last

extension Last {
  /// - 正: last night
  ///
  ///   ```swift
  ///   Last {
  ///     Night()
  ///   }
  ///   ```
  /// - 誤: last day。「昨日」は yesterday と言う
  ///
  ///   ```swift
  ///   Last {
  ///     Day()
  ///   }
  ///   ```
  public func callAsFunction<N: TakesLast>(_ noun: () -> N) -> DeterminedNoun<N, Self>
  where N.Form: SingularCountForm { noun().determined(by: Self.self) }

  @_disfavoredOverload
  @available(*, unavailable, message: "限定詞の last は、night や week などの時を表す名詞に付きます。the last phone の last は形容詞です")
  public func callAsFunction<N: NounHeaded>(_ noun: () -> N) -> DeterminedNoun<N, Self> { fatalError() }
}

// MARK: - 限定詞を忘れたとき

extension Past where Time == NoTime {
  @_disfavoredOverload
  @available(*, unavailable, message: "時を表す語句ではありません。yesterday などの副詞か、every / last / this の付いた時の名詞を渡します")
  public init<N: NounHeaded>(_ noun: () -> N) { fatalError() }

  @available(*, unavailable, message: "時を表す名詞には、last や every などの限定詞が必要です: Last { Night() }")
  public init<N: _BareSingular>(_ noun: () -> N) { fatalError() }

  @available(*, unavailable, message: "時を表す句は、{ } の中に書きます: .past { Last { Night() } }")
  public init(_ noun: some NounHeaded) { fatalError() }
}

extension Present where Time == NoTime {
  @_disfavoredOverload
  @available(*, unavailable, message: "時を表す語句ではありません。yesterday などの副詞か、every / last / this の付いた時の名詞を渡します")
  public init<N: NounHeaded>(_ noun: () -> N) { fatalError() }

  @available(*, unavailable, message: "時を表す名詞には、every や this などの限定詞が必要です: Every { Day() }")
  public init<N: _BareSingular>(_ noun: () -> N) { fatalError() }

  @available(*, unavailable, message: "時を表す句は、{ } の中に書きます: .present { Every { Day() } }")
  public init(_ noun: some NounHeaded) { fatalError() }
}

// The same explanations for `.past { … }` and `.present { … }`.

extension Tense where Self == Past<NoTime> {
  @_disfavoredOverload
  @available(*, unavailable, message: "時を表す語句ではありません。yesterday などの副詞か、every / last / this の付いた時の名詞を渡します")
  public static func past<N: NounHeaded>(_ noun: () -> N) -> Self { fatalError() }

  @available(*, unavailable, message: "時を表す名詞には、last や every などの限定詞が必要です: Last { Night() }")
  public static func past<N: _BareSingular>(_ noun: () -> N) -> Self { fatalError() }

  @available(*, unavailable, message: "時を表す句は、{ } の中に書きます: .past { Last { Night() } }")
  public static func past(_ noun: some NounHeaded) -> Self { fatalError() }
}

extension Tense where Self == Present<NoTime> {
  @_disfavoredOverload
  @available(*, unavailable, message: "時を表す語句ではありません。yesterday などの副詞か、every / last / this の付いた時の名詞を渡します")
  public static func present<N: NounHeaded>(_ noun: () -> N) -> Self { fatalError() }

  @available(*, unavailable, message: "時を表す名詞には、every や this などの限定詞が必要です: Every { Day() }")
  public static func present<N: _BareSingular>(_ noun: () -> N) -> Self { fatalError() }

  @available(*, unavailable, message: "時を表す句は、{ } の中に書きます: .present { Every { Day() } }")
  public static func present(_ noun: some NounHeaded) -> Self { fatalError() }
}
