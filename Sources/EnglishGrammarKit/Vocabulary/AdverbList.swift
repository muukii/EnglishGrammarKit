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

public struct EveryDay: Phrase, PresentTime, PastTime {
  public static let text = "every day"
  public init() {}
}
public struct Today: Adverb, PresentTime, PastTime {
  public static let text = "today"
  public init() {}
}

// MARK: - 時（過去形とだけ使う）

public struct Yesterday: Adverb, PastTime {
  public static let text = "yesterday"
  public init() {}
}
public struct LastNight: Phrase, PastTime {
  public static let text = "last night"
  public init() {}
}
public struct LastWeek: Phrase, PastTime {
  public static let text = "last week"
  public init() {}
}
public struct ThisMorning: Phrase, PastTime {
  public static let text = "this morning"
  public init() {}
}
