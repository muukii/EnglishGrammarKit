// 副詞と、時を表す語の一覧。どの型の値かで、置ける場所や一緒に使える時制が決まります。

// MARK: - 様子（動詞の前か、文の終わり）

extension MannerAdverb {
  public static let quickly = MannerAdverb("quickly")
  public static let slowly = MannerAdverb("slowly")
  public static let quietly = MannerAdverb("quietly")
  public static let carefully = MannerAdverb("carefully")
}

// MARK: - 様子（動詞と目的語の後ろだけ）

extension FinalMannerAdverb {
  public static let well = FinalMannerAdverb("well")
  public static let hard = FinalMannerAdverb("hard")
}

// MARK: - 頻度

extension FrequencyAdverb {
  public static let always = FrequencyAdverb("always")
  public static let usually = FrequencyAdverb("usually")
  public static let often = FrequencyAdverb("often")
}

// MARK: - 焦点（一般動詞の前、be や助動詞の後ろ）

extension FocusAdverb {
  public static let also = FocusAdverb("also")
}

// MARK: - 場所

extension PlaceAdverb {
  public static let here = PlaceAdverb("here")
  public static let there = PlaceAdverb("there")
}

// MARK: - 行き先（移動の動詞だけ）

extension DirectionAdverb {
  public static let home = DirectionAdverb("home")
}

// MARK: - 現在形と一緒に使う時

extension PresentTime {
  public static let everyDay = PresentTime("every day")
  public static let today = PresentTime("today")
}

// MARK: - 過去形と一緒に使う時

extension PastTime {
  public static let yesterday = PastTime("yesterday")
  public static let lastNight = PastTime("last night")
  public static let lastWeek = PastTime("last week")
  public static let thisMorning = PastTime("this morning")
  public static let today = PastTime("today")
  public static let everyDay = PastTime("every day")
}
