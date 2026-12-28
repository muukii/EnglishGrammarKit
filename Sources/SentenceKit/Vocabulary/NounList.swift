// 名詞の一覧。その単語について知っておくことだけを書いています。
//
// - 数えられるか: CountableNoun / UncountableNoun
// - 人か物か: PersonNoun / ThingNoun
// - 不規則な複数形: plural
// - つづりと違う最初の音: sound


// MARK: - 可算名詞（物・動物・場所）

public struct Phone: CountableNoun, ThingNoun {
  public static let forms = CountableForms("phone")
  public init() {}
}
public struct Table: CountableNoun, ThingNoun {
  public static let forms = CountableForms("table")
  public init() {}
}
public struct Book: CountableNoun, ThingNoun {
  public static let forms = CountableForms("book")
  public init() {}
}
public struct Letter: CountableNoun, ThingNoun {
  public static let forms = CountableForms("letter")
  public init() {}
}
public struct Email: CountableNoun, ThingNoun {
  public static let forms = CountableForms("email")
  public init() {}
}
public struct Movie: CountableNoun, ThingNoun {
  public static let forms = CountableForms("movie")
  public init() {}
}
public struct Problem: CountableNoun, ThingNoun {
  public static let forms = CountableForms("problem")
  public init() {}
}
public struct Team: CountableNoun, ThingNoun {
  public static let forms = CountableForms("team")
  public init() {}
}
public struct Apple: CountableNoun, ThingNoun {
  public static let forms = CountableForms("apple")
  public init() {}
}
public struct Umbrella: CountableNoun, ThingNoun {
  public static let forms = CountableForms("umbrella")
  public init() {}
}
public struct Gift: CountableNoun, ThingNoun {
  public static let forms = CountableForms("gift")
  public init() {}
}
public struct Reaction: CountableNoun, ThingNoun {
  public static let forms = CountableForms("reaction")
  public init() {}
}
public struct Box: CountableNoun, ThingNoun {
  public static let forms = CountableForms("box")
  public init() {}
}
public struct Dog: CountableNoun, ThingNoun {
  public static let forms = CountableForms("dog")
  public init() {}
}
public struct Room: CountableNoun, ThingNoun {
  public static let forms = CountableForms("room")
  public init() {}
}
public struct City: CountableNoun, ThingNoun {
  public static let forms = CountableForms("city")
  public init() {}
}
public struct University: CountableNoun, ThingNoun {
  public static let forms = CountableForms("university", sound: .consonant)
  public init() {}
}

// MARK: - 可算名詞（人）

public struct Friend: CountableNoun, PersonNoun {
  public static let forms = CountableForms("friend")
  public init() {}
}
public struct Teacher: CountableNoun, PersonNoun {
  public static let forms = CountableForms("teacher")
  public init() {}
}
public struct Student: CountableNoun, PersonNoun {
  public static let forms = CountableForms("student")
  public init() {}
}
public struct Man: CountableNoun, PersonNoun {
  public static let forms = CountableForms("man", plural: "men")
  public init() {}
}
public struct Woman: CountableNoun, PersonNoun {
  public static let forms = CountableForms("woman", plural: "women")
  public init() {}
}
public struct Child: CountableNoun, PersonNoun {
  public static let forms = CountableForms("child", plural: "children")
  public init() {}
}

// MARK: - 本来の目的で行くとき、冠詞が要らない名詞

public struct School: ActivityPlaceNoun {
  public static let forms = CountableForms("school")
  public init() {}
}

// MARK: - 不可算名詞

public struct Water: UncountableNoun {
  public static let word = Word("water")
  public init() {}
}
public struct Coffee: UncountableNoun {
  public static let word = Word("coffee")
  public init() {}
}
public struct Music: UncountableNoun {
  public static let word = Word("music")
  public init() {}
}
public struct English: UncountableNoun {
  public static let word = Word("English")
  public init() {}
}
