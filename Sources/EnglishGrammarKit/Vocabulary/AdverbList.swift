// 副詞と、時を表す語の一覧。準拠している protocol で、置ける場所や一緒に使える時制が決まります。

// MARK: - 様子（動詞の前か、文の終わり）

public struct Quickly: MannerAdverb, Gradable {
  public static let text = "quickly"
  public init() {}
}
public struct Slowly: MannerAdverb, Gradable {
  public static let text = "slowly"
  public init() {}
}
public struct Quietly: MannerAdverb, Gradable {
  public static let text = "quietly"
  public init() {}
}
public struct Carefully: MannerAdverb, Gradable {
  public static let text = "carefully"
  public init() {}
}

// MARK: - 様子（動詞と目的語の後ろだけ）

public struct Well: FinalMannerAdverb, Gradable {
  public static let text = "well"
  public init() {}
}
public struct Hard: FinalMannerAdverb, Gradable {
  public static let text = "hard"
  public init() {}
}

// MARK: - 頻度

public struct Always: FrequencyAdverb {
  public static let text = "always"
  public init() {}
}
public struct Usually: FrequencyAdverb {
  public static let text = "usually"
  public init() {}
}
public struct Often: FrequencyAdverb, Gradable {
  public static let text = "often"
  public init() {}
}

// MARK: - 時（文の終わり。時制は決まらない）

public struct Soon: TimeAdverb, Gradable {
  public static let text = "soon"
  public init() {}
}

// MARK: - 焦点（一般動詞の前、be や助動詞の後ろ）

public struct Also: FocusAdverb {
  public static let text = "also"
  public init() {}
}

// MARK: - 場所

public struct Here: PlaceAdverb {
  public static let text = "here"
  public init() {}
}
public struct There: PlaceAdverb {
  public static let text = "there"
  public init() {}
}

// MARK: - 行き先（移動や到着の動詞だけ）

public struct Home: DirectionAdverb {
  public static let text = "home"
  public init() {}
}

// MARK: - 時（現在形とも過去形とも使う）
//
// every day や last night は語ではなく句なので、ここにはありません。Every { Day() } のように組み立てます。

public struct Today: Adverb, PresentTime, PastTime {
  public static let text = "today"
  public init() {}
}

// MARK: - 時（過去形とだけ使う）

public struct Yesterday: Adverb, PastTime {
  public static let text = "yesterday"
  public init() {}
}

// MARK: - ドットで書く形
//
// .manner(.quickly) は .manner(Quickly()) と同じ型です。
// 種類ごとの protocol に足すので、.frequency(. まで打つと、頻度の副詞だけが候補に出ます。

extension MannerAdverb where Self == Quickly { public static var quickly: Self { Quickly() } }
extension MannerAdverb where Self == Slowly { public static var slowly: Self { Slowly() } }
extension MannerAdverb where Self == Quietly { public static var quietly: Self { Quietly() } }
extension MannerAdverb where Self == Carefully { public static var carefully: Self { Carefully() } }
extension FinalMannerAdverb where Self == Well { public static var well: Self { Well() } }
extension FinalMannerAdverb where Self == Hard { public static var hard: Self { Hard() } }
extension FrequencyAdverb where Self == Always { public static var always: Self { Always() } }
extension FrequencyAdverb where Self == Usually { public static var usually: Self { Usually() } }
extension FrequencyAdverb where Self == Often { public static var often: Self { Often() } }
extension TimeAdverb where Self == Soon { public static var soon: Self { Soon() } }
extension FocusAdverb where Self == Also { public static var also: Self { Also() } }
extension PlaceAdverb where Self == Here { public static var here: Self { Here() } }
extension PlaceAdverb where Self == There { public static var there: Self { There() } }
// home は、使えない動詞に付けたときも説明が出るように、場所と行き先に共通の protocol に足します。
extension _LocationAdverb where Self == Home { public static var home: Self { Home() } }
extension TimeExpression where Self == Today { public static var today: Self { Today() } }
extension TimeExpression where Self == Yesterday { public static var yesterday: Self { Yesterday() } }
