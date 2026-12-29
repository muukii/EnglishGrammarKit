// 名詞の一覧。その単語について知っておくことだけを書いています。
//
// - 数えられるか: CountableNoun / UncountableNoun
// - 人か物か: RefersToPerson / RefersToThing
// - 不規則な複数形: plural
// - つづりと違う最初の音: sound


// MARK: - 可算名詞（物・動物・場所）

public struct Phone: CountableNoun, RefersToThing {
  public static let forms = CountableForms("phone")
  public init() {}
}
public struct Table: CountableNoun, RefersToThing {
  public static let forms = CountableForms("table")
  public init() {}
}
public struct Book: CountableNoun, RefersToThing {
  public static let forms = CountableForms("book")
  public init() {}
}
public struct Letter: CountableNoun, RefersToThing {
  public static let forms = CountableForms("letter")
  public init() {}
}
public struct Email: CountableNoun, RefersToThing {
  public static let forms = CountableForms("email")
  public init() {}
}
public struct Movie: CountableNoun, RefersToThing {
  public static let forms = CountableForms("movie")
  public init() {}
}
public struct Problem: CountableNoun, RefersToThing {
  public static let forms = CountableForms("problem")
  public init() {}
}
public struct Team: CountableNoun, RefersToThing {
  public static let forms = CountableForms("team")
  public init() {}
}
public struct Apple: CountableNoun, RefersToThing {
  public static let forms = CountableForms("apple")
  public init() {}
}
public struct Umbrella: CountableNoun, RefersToThing {
  public static let forms = CountableForms("umbrella")
  public init() {}
}
public struct Gift: CountableNoun, RefersToThing {
  public static let forms = CountableForms("gift")
  public init() {}
}
public struct Reaction: CountableNoun, RefersToThing {
  public static let forms = CountableForms("reaction")
  public init() {}
}
public struct Box: CountableNoun, RefersToThing {
  public static let forms = CountableForms("box")
  public init() {}
}
public struct Dog: CountableNoun, RefersToThing {
  public static let forms = CountableForms("dog")
  public init() {}
}
public struct Room: CountableNoun, RefersToThing {
  public static let forms = CountableForms("room")
  public init() {}
}
public struct City: CountableNoun, RefersToThing {
  public static let forms = CountableForms("city")
  public init() {}
}
public struct University: CountableNoun, RefersToThing {
  public static let forms = CountableForms("university", sound: .consonant)
  public init() {}
}

// MARK: - 可算名詞（時）

public struct Day: CountableNoun, RefersToTime {
  public static let forms = CountableForms("day")
  public init() {}
}
public struct Morning: CountableNoun, RefersToTime {
  public static let forms = CountableForms("morning")
  public init() {}
}
public struct Night: CountableNoun, TakesLast {
  public static let forms = CountableForms("night")
  public init() {}
}
public struct Week: CountableNoun, TakesLast {
  public static let forms = CountableForms("week")
  public init() {}
}
public struct Month: CountableNoun, TakesLast {
  public static let forms = CountableForms("month")
  public init() {}
}
public struct Year: CountableNoun, TakesLast {
  public static let forms = CountableForms("year")
  public init() {}
}

// MARK: - 可算名詞（人）

public struct Friend: CountableNoun, RefersToPerson {
  public static let forms = CountableForms("friend")
  public init() {}
}
public struct Teacher: CountableNoun, RefersToPerson {
  public static let forms = CountableForms("teacher")
  public init() {}
}
public struct Student: CountableNoun, RefersToPerson {
  public static let forms = CountableForms("student")
  public init() {}
}
public struct Man: CountableNoun, RefersToPerson {
  public static let forms = CountableForms("man", plural: "men")
  public init() {}
}
public struct Woman: CountableNoun, RefersToPerson {
  public static let forms = CountableForms("woman", plural: "women")
  public init() {}
}
public struct Child: CountableNoun, RefersToPerson {
  public static let forms = CountableForms("child", plural: "children")
  public init() {}
}

// MARK: - 本来の目的で行くとき、冠詞が要らない名詞

public struct School: ActivityPlaceNoun {
  public static let forms = CountableForms("school")
  public init() {}
}

// MARK: - 不可算名詞

public struct Water: Beverage {
  public static let spelling = Spelling("water")
  public init() {}
}
public struct Coffee: Beverage {
  public static let spelling = Spelling("coffee")
  public init() {}
}
public struct Music: UncountableNoun {
  public static let spelling = Spelling("music")
  public init() {}
}
public struct English: UncountableNoun {
  public static let spelling = Spelling("English")
  public init() {}
}

// MARK: - ドットで書く形
//
// Buy(object: .music) は Buy(object: Music()) と同じ型です。1語だけで場所を埋められる名詞なので、こう書けます。

extension NounHeaded where Self == School { public static var school: Self { School() } }
extension SubjectPosition where Self == Water { public static var water: Self { Water() } }
extension SubjectPosition where Self == Coffee { public static var coffee: Self { Coffee() } }
extension SubjectPosition where Self == Music { public static var music: Self { Music() } }
extension SubjectPosition where Self == English { public static var english: Self { English() } }

// 可算名詞の単数は、1語だけでは場所を埋められません。
// .phone と書くと Phone() と同じく、限定詞が必要だというエラーになります。

extension NounHeaded where Self == Phone { public static var phone: Self { Phone() } }
extension NounHeaded where Self == Table { public static var table: Self { Table() } }
extension NounHeaded where Self == Book { public static var book: Self { Book() } }
extension NounHeaded where Self == Letter { public static var letter: Self { Letter() } }
extension NounHeaded where Self == Email { public static var email: Self { Email() } }
extension NounHeaded where Self == Movie { public static var movie: Self { Movie() } }
extension NounHeaded where Self == Problem { public static var problem: Self { Problem() } }
extension NounHeaded where Self == Team { public static var team: Self { Team() } }
extension NounHeaded where Self == Apple { public static var apple: Self { Apple() } }
extension NounHeaded where Self == Umbrella { public static var umbrella: Self { Umbrella() } }
extension NounHeaded where Self == Gift { public static var gift: Self { Gift() } }
extension NounHeaded where Self == Reaction { public static var reaction: Self { Reaction() } }
extension NounHeaded where Self == Box { public static var box: Self { Box() } }
extension NounHeaded where Self == Dog { public static var dog: Self { Dog() } }
extension NounHeaded where Self == Room { public static var room: Self { Room() } }
extension NounHeaded where Self == City { public static var city: Self { City() } }
extension NounHeaded where Self == University { public static var university: Self { University() } }
extension NounHeaded where Self == Day { public static var day: Self { Day() } }
extension NounHeaded where Self == Morning { public static var morning: Self { Morning() } }
extension NounHeaded where Self == Night { public static var night: Self { Night() } }
extension NounHeaded where Self == Week { public static var week: Self { Week() } }
extension NounHeaded where Self == Month { public static var month: Self { Month() } }
extension NounHeaded where Self == Year { public static var year: Self { Year() } }
extension NounHeaded where Self == Friend { public static var friend: Self { Friend() } }
extension NounHeaded where Self == Teacher { public static var teacher: Self { Teacher() } }
extension NounHeaded where Self == Student { public static var student: Self { Student() } }
extension NounHeaded where Self == Man { public static var man: Self { Man() } }
extension NounHeaded where Self == Woman { public static var woman: Self { Woman() } }
extension NounHeaded where Self == Child { public static var child: Self { Child() } }
