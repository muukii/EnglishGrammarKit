// 名詞の一覧。1行に、その単語について知っておくことだけを書いています。
//
// - 数えられるか: CountableNoun / UncountableNoun
// - 人か物か: <Person> / <Thing>
// - 不規則な複数形: plural
// - つづりと違う最初の音: sound

// MARK: - 可算名詞（物・動物・場所）

public let phone = CountableNoun<Thing>("phone")
public let table = CountableNoun<Thing>("table")
public let book = CountableNoun<Thing>("book")
public let letter = CountableNoun<Thing>("letter")
public let email = CountableNoun<Thing>("email")
public let movie = CountableNoun<Thing>("movie")
public let problem = CountableNoun<Thing>("problem")
public let team = CountableNoun<Thing>("team")
public let apple = CountableNoun<Thing>("apple")
public let umbrella = CountableNoun<Thing>("umbrella")
public let gift = CountableNoun<Thing>("gift")
public let reaction = CountableNoun<Thing>("reaction")
public let box = CountableNoun<Thing>("box")
public let dog = CountableNoun<Thing>("dog")
public let room = CountableNoun<Thing>("room")
public let city = CountableNoun<Thing>("city")
public let university = CountableNoun<Thing>("university", sound: .consonant)

// MARK: - 可算名詞（人）

public let friend = CountableNoun<Person>("friend")
public let teacher = CountableNoun<Person>("teacher")
public let student = CountableNoun<Person>("student")
public let man = CountableNoun<Person>("man", plural: "men")
public let woman = CountableNoun<Person>("woman", plural: "women")
public let child = CountableNoun<Person>("child", plural: "children")

// MARK: - 本来の目的で行くとき、冠詞が要らない名詞

public let school = ActivityPlaceNoun("school")

// MARK: - 不可算名詞

public let water = UncountableNoun("water")
public let coffee = UncountableNoun("coffee")
public let music = UncountableNoun("music")
public let English = UncountableNoun("English")
