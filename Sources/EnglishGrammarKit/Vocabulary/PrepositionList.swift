// 前置詞の一覧。準拠している protocol で、場所を表せるか、school の前で冠詞が要らないかが決まります。
//
// 1行目が単語、2行目がその前置詞句です。On { The { Table() } } のように書きます。

public enum OnPreposition: PlacePreposition { public static let text = "on" }
/// on the table
public typealias On<Object: _Argument> = PrepositionalPhrase<OnPreposition, Object>

public enum InPreposition: PlacePreposition { public static let text = "in" }
/// in the room
public typealias In<Object: _Argument> = PrepositionalPhrase<InPreposition, Object>

public enum AtPreposition: PlacePreposition, TakesActivityPlace { public static let text = "at" }
/// at the city / at school
public typealias At<Object: _Argument> = PrepositionalPhrase<AtPreposition, Object>

public enum ToPreposition: TakesActivityPlace { public static let text = "to" }
/// to the city / to school
public typealias To<Object: _Argument> = PrepositionalPhrase<ToPreposition, Object>

public enum FromPreposition: TakesActivityPlace { public static let text = "from" }
/// from the city / from school
public typealias From<Object: _Argument> = PrepositionalPhrase<FromPreposition, Object>

public enum WithPreposition: Preposition { public static let text = "with" }
/// with him
public typealias With<Object: _Argument> = PrepositionalPhrase<WithPreposition, Object>

public enum ForPreposition: Preposition { public static let text = "for" }
/// for him
public typealias For<Object: _Argument> = PrepositionalPhrase<ForPreposition, Object>

public enum AboutPreposition: Preposition { public static let text = "about" }
/// about the movie
public typealias About<Object: _Argument> = PrepositionalPhrase<AboutPreposition, Object>
