// 人称代名詞の一覧。主格、目的格、動詞の形（am / is / are）の順に書いています。

public let I = Pronoun<Singular, Person>("I", "me", .firstSingular)
public let you = Pronoun<Singular, Person>("you", "you", .plain)
public let he = Pronoun<Singular, Person>("he", "him", .thirdSingular)
public let she = Pronoun<Singular, Person>("she", "her", .thirdSingular)
public let it = Pronoun<Singular, Thing>("it", "it", .thirdSingular)
public let we = Pronoun<Plural, Person>("we", "us", .plain)
public let they = Pronoun<Plural, Person>("they", "them", .plain)

/// 複数の「あなたたち」。形は you と同じですが、補語は複数形です: You are teachers.
public let youPlural = Pronoun<Plural, Person>("you", "you", .plain)

/// 1人を指す they。動詞は are のままで、補語は単数です: They are a teacher.
public let theySingular = Pronoun<Singular, Person>("they", "them", .plain)

/// 物を指す they: They are phones.
public let theyThings = Pronoun<Plural, Thing>("they", "them", .plain)

// MARK: - 不定代名詞

/// だれか。「だれかの」は their、「その人を」は them（`theySingular`）で受けます。
public let someone = IndefinitePronoun<Person>("someone")
public let something = IndefinitePronoun<Thing>("something")
