// 代名詞の一覧。主格、目的格、動詞の形（am / is / are）の順に書いています。

// MARK: - 人称代名詞

public struct I: PersonalPronoun, RefersToPerson {
  public typealias Number = Singular
  public static let forms = PronounForms("I", "me", .firstSingular)
  public init() {}
}
public struct You: PersonalPronoun, RefersToPerson {
  public typealias Number = Singular
  public static let forms = PronounForms("you", "you", .plain)
  public init() {}
}
public struct He: PersonalPronoun, RefersToPerson {
  public typealias Number = Singular
  public static let forms = PronounForms("he", "him", .thirdSingular)
  public init() {}
}
public struct She: PersonalPronoun, RefersToPerson {
  public typealias Number = Singular
  public static let forms = PronounForms("she", "her", .thirdSingular)
  public init() {}
}
/// 「それ」。「〜することは…だ」の it は、形式主語の ``FormalIt`` です。
public struct It: PersonalPronoun, RefersToThing {
  public typealias Number = Singular
  public static let forms = PronounForms("it", "it", .thirdSingular)
  public init() {}
}
public struct We: PersonalPronoun, RefersToPerson {
  public typealias Number = Plural
  public static let forms = PronounForms("we", "us", .plain)
  public init() {}
}
public struct They: PersonalPronoun, RefersToPerson {
  public typealias Number = Plural
  public static let forms = PronounForms("they", "them", .plain)
  public init() {}
}
/// 複数の「あなたたち」。形は you と同じですが、補語は複数形です: You are teachers.
public struct YouPlural: PersonalPronoun, RefersToPerson {
  public typealias Number = Plural
  public static let forms = PronounForms("you", "you", .plain)
  public init() {}
}
/// 1人を指す they。動詞は are のままで、補語は単数です: They are a teacher.
public struct TheySingular: PersonalPronoun, RefersToPerson {
  public typealias Number = Singular
  public static let forms = PronounForms("they", "them", .plain)
  public init() {}
}
/// 物を指す they: They are phones.
public struct TheyThings: PersonalPronoun, RefersToThing {
  public typealias Number = Plural
  public static let forms = PronounForms("they", "them", .plain)
  public init() {}
}

// MARK: - 不定代名詞

/// だれか。「だれかの」は their、「その人を」は them（``TheySingular``）で受けます。
public struct Someone: IndefinitePronoun, RefersToPerson {
  public static let spelling = Spelling("someone")
  public init() {}
}
/// すべてのこと。後ろの節で説明すると、「〜はそれだけ」という意味になります: All he did was treat you.
public struct All: IndefinitePronoun, RefersToThing {
  public static let spelling = Spelling("all")
  public init() {}
}
/// 何か。
public struct Something: IndefinitePronoun, RefersToThing {
  public static let spelling = Spelling("something")
  public init() {}
}

// MARK: - ドットで書く形
//
// Make(object: .he, …) は、He() を渡したときと同じ型です。主語にも目的語にもなれるので、SubjectPosition に足します。

extension SubjectPosition where Self == I { public static var i: Self { I() } }
extension SubjectPosition where Self == You { public static var you: Self { You() } }
extension SubjectPosition where Self == He { public static var he: Self { He() } }
extension SubjectPosition where Self == She { public static var she: Self { She() } }
extension SubjectPosition where Self == It { public static var it: Self { It() } }
extension SubjectPosition where Self == We { public static var we: Self { We() } }
extension SubjectPosition where Self == They { public static var they: Self { They() } }
extension SubjectPosition where Self == YouPlural { public static var youPlural: Self { YouPlural() } }
extension SubjectPosition where Self == TheySingular { public static var theySingular: Self { TheySingular() } }
extension SubjectPosition where Self == TheyThings { public static var theyThings: Self { TheyThings() } }
extension SubjectPosition where Self == Someone { public static var someone: Self { Someone() } }
extension SubjectPosition where Self == All { public static var all: Self { All() } }
extension SubjectPosition where Self == Something { public static var something: Self { Something() } }
