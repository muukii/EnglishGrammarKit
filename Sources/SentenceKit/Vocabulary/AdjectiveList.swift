// 形容詞の一覧。どこに置けるかと、並べるときの種類を書いています。

// MARK: - 名詞の前にも、補語にも置けて、it is … to にも使える

public struct Good: AttributiveAdjective, DescribesAction {
  public static let form = AdjectiveForm("good", .opinion)
  public init() {}
}
public struct Great: AttributiveAdjective, DescribesAction {
  public static let form = AdjectiveForm("great", .opinion)
  public init() {}
}
public struct Beautiful: AttributiveAdjective, DescribesAction {
  public static let form = AdjectiveForm("beautiful", .opinion)
  public init() {}
}
public struct Interesting: AttributiveAdjective, DescribesAction {
  public static let form = AdjectiveForm("interesting", .opinion)
  public init() {}
}
public struct Stressful: AttributiveAdjective, DescribesAction {
  public static let form = AdjectiveForm("stressful", .opinion)
  public init() {}
}

// MARK: - 名詞の前にも、補語にも置ける

public struct Happy: AttributiveAdjective {
  public static let form = AdjectiveForm("happy", .opinion)
  public init() {}
}
public struct Busy: AttributiveAdjective {
  public static let form = AdjectiveForm("busy", .opinion)
  public init() {}
}
public struct Tired: AttributiveAdjective {
  public static let form = AdjectiveForm("tired", .opinion)
  public init() {}
}
public struct Big: AttributiveAdjective {
  public static let form = AdjectiveForm("big", .size)
  public init() {}
}
public struct Small: AttributiveAdjective {
  public static let form = AdjectiveForm("small", .size)
  public init() {}
}
public struct Old: AttributiveAdjective {
  public static let form = AdjectiveForm("old", .age)
  public init() {}
}
public struct New: AttributiveAdjective {
  public static let form = AdjectiveForm("new", .age)
  public init() {}
}
public struct Young: AttributiveAdjective {
  public static let form = AdjectiveForm("young", .age)
  public init() {}
}
public struct Red: AttributiveAdjective {
  public static let form = AdjectiveForm("red", .color)
  public init() {}
}
public struct Blue: AttributiveAdjective {
  public static let form = AdjectiveForm("blue", .color)
  public init() {}
}
public struct Black: AttributiveAdjective {
  public static let form = AdjectiveForm("black", .color)
  public init() {}
}

// MARK: - 補語にだけ置ける

public struct Asleep: Adjective {
  public static let form = AdjectiveForm("asleep", .opinion)
  public init() {}
}
public struct Awake: Adjective {
  public static let form = AdjectiveForm("awake", .opinion)
  public init() {}
}
public struct Afraid: Adjective {
  public static let form = AdjectiveForm("afraid", .opinion)
  public init() {}
}
