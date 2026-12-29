// 形容詞の一覧。どこに置けるかと、並べるときの種類を書いています。

// MARK: - 名詞の前にも、補語にも置けて、it is … to にも使える

public struct Good: AttributiveAdjective, DescribesAction, Gradable {
  public static let form = AdjectiveForm("good", .opinion)
  public init() {}
}
public struct Great: AttributiveAdjective, DescribesAction, Gradable {
  public static let form = AdjectiveForm("great", .opinion)
  public init() {}
}
public struct Beautiful: AttributiveAdjective, DescribesAction, Gradable {
  public static let form = AdjectiveForm("beautiful", .opinion)
  public init() {}
}
public struct Interesting: AttributiveAdjective, DescribesAction, Gradable {
  public static let form = AdjectiveForm("interesting", .opinion)
  public init() {}
}
public struct Stressful: AttributiveAdjective, DescribesAction, Gradable {
  public static let form = AdjectiveForm("stressful", .opinion)
  public init() {}
}

// MARK: - 名詞の前にも、補語にも置ける

public struct Happy: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("happy", .opinion)
  public init() {}
}
public struct Busy: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("busy", .opinion)
  public init() {}
}
public struct Tired: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("tired", .opinion)
  public init() {}
}
public struct Big: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("big", .size)
  public init() {}
}
public struct Small: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("small", .size)
  public init() {}
}
public struct Old: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("old", .age)
  public init() {}
}
public struct New: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("new", .age)
  public init() {}
}
public struct Young: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("young", .age)
  public init() {}
}
public struct Red: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("red", .color)
  public init() {}
}
public struct Blue: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("blue", .color)
  public init() {}
}
public struct Black: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("black", .color)
  public init() {}
}

public struct Tall: AttributiveAdjective, Gradable {
  public static let form = AdjectiveForm("tall", .size)
  public init() {}
}
/// 程度がないので、Gradable ではありません。
public struct Married: AttributiveAdjective {
  public static let form = AdjectiveForm("married", .opinion)
  public init() {}
}

// MARK: - 可能性や必要を言う（as soon as possible の基準になれる）

public struct Possible: AttributiveAdjective, DescribesPossibility, Gradable {
  public static let form = AdjectiveForm("possible", .opinion)
  public init() {}
}
public struct Necessary: AttributiveAdjective, DescribesPossibility, Gradable {
  public static let form = AdjectiveForm("necessary", .opinion)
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
public struct Afraid: Adjective, Gradable {
  public static let form = AdjectiveForm("afraid", .opinion)
  public init() {}
}

// MARK: - ドットで書く形
//
// Be(complement: .great) は Be(complement: Great()) と、.adjective(.old) は .adjective(Old()) と同じ型です。

extension AdjectivePhrase where Self == Good { public static var good: Self { Good() } }
extension AdjectivePhrase where Self == Great { public static var great: Self { Great() } }
extension AdjectivePhrase where Self == Beautiful { public static var beautiful: Self { Beautiful() } }
extension AdjectivePhrase where Self == Interesting { public static var interesting: Self { Interesting() } }
extension AdjectivePhrase where Self == Stressful { public static var stressful: Self { Stressful() } }
extension AdjectivePhrase where Self == Happy { public static var happy: Self { Happy() } }
extension AdjectivePhrase where Self == Busy { public static var busy: Self { Busy() } }
extension AdjectivePhrase where Self == Tired { public static var tired: Self { Tired() } }
extension AdjectivePhrase where Self == Big { public static var big: Self { Big() } }
extension AdjectivePhrase where Self == Small { public static var small: Self { Small() } }
extension AdjectivePhrase where Self == Old { public static var old: Self { Old() } }
extension AdjectivePhrase where Self == New { public static var new: Self { New() } }
extension AdjectivePhrase where Self == Young { public static var young: Self { Young() } }
extension AdjectivePhrase where Self == Red { public static var red: Self { Red() } }
extension AdjectivePhrase where Self == Blue { public static var blue: Self { Blue() } }
extension AdjectivePhrase where Self == Black { public static var black: Self { Black() } }
extension AdjectivePhrase where Self == Tall { public static var tall: Self { Tall() } }
extension AdjectivePhrase where Self == Married { public static var married: Self { Married() } }
extension AdjectivePhrase where Self == Possible { public static var possible: Self { Possible() } }
extension AdjectivePhrase where Self == Necessary { public static var necessary: Self { Necessary() } }
extension AdjectivePhrase where Self == Asleep { public static var asleep: Self { Asleep() } }
extension AdjectivePhrase where Self == Awake { public static var awake: Self { Awake() } }
extension AdjectivePhrase where Self == Afraid { public static var afraid: Self { Afraid() } }
