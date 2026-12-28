// 形容詞の一覧。どこに置けるかと、並べるときの種類を書いています。

// MARK: - 名詞の前にも、補語にも置けて、it is … to にも使える

extension Adjective where Position == Evaluative {
  public static var good: Self { Self("good", .opinion) }
  public static var great: Self { Self("great", .opinion) }
  public static var beautiful: Self { Self("beautiful", .opinion) }
  public static var interesting: Self { Self("interesting", .opinion) }
  public static var stressful: Self { Self("stressful", .opinion) }
}

// MARK: - 名詞の前にも、補語にも置ける

extension Adjective where Position == AnyPosition {
  public static var happy: Self { Self("happy", .opinion) }
  public static var busy: Self { Self("busy", .opinion) }
  public static var tired: Self { Self("tired", .opinion) }
  public static var big: Self { Self("big", .size) }
  public static var small: Self { Self("small", .size) }
  public static var old: Self { Self("old", .age) }
  public static var new: Self { Self("new", .age) }
  public static var young: Self { Self("young", .age) }
  public static var red: Self { Self("red", .color) }
  public static var blue: Self { Self("blue", .color) }
  public static var black: Self { Self("black", .color) }
}

// MARK: - 補語にだけ置ける

extension Adjective where Position == PredicateOnly {
  public static var asleep: Self { Self("asleep", .opinion) }
  public static var awake: Self { Self("awake", .opinion) }
  public static var afraid: Self { Self("afraid", .opinion) }
}
