// 限定詞の一覧。冠詞、所有格、指示形容詞、数量の順です。どの名詞に付くかは、Grammar/Determiners.swift にあります。

/// a / an。すぐ後ろの単語の音で、どちらになるかが決まります。
public enum IndefiniteArticle: Determiner { public static let _determiner = _Determiner.indefinite }
public enum The: Determiner { public static let _determiner = _Determiner.word("the") }

public enum My: Determiner { public static let _determiner = _Determiner.word("my") }
public enum Your: Determiner { public static let _determiner = _Determiner.word("your") }
public enum His: Determiner { public static let _determiner = _Determiner.word("his") }
public enum Her: Determiner { public static let _determiner = _Determiner.word("her") }
public enum Its: Determiner { public static let _determiner = _Determiner.word("its") }
public enum Our: Determiner { public static let _determiner = _Determiner.word("our") }
public enum Their: Determiner { public static let _determiner = _Determiner.word("their") }

public enum This: Determiner { public static let _determiner = _Determiner.word("this") }
public enum These: Determiner { public static let _determiner = _Determiner.word("these") }

public enum Every: Determiner { public static let _determiner = _Determiner.word("every") }
public enum Many: Determiner { public static let _determiner = _Determiner.word("many") }
public enum Much: Determiner { public static let _determiner = _Determiner.word("much") }
