// 限定詞の一覧。冠詞、所有格、指示形容詞、数量の順です。どの名詞に付くかは、Grammar/Determiners.swift にあります。

/// a / an。すぐ後ろの単語の音で、どちらになるかが決まります。
public struct IndefiniteArticle: _SingularDeterminer {
  public static let _determiner = _Determiner.indefinite
  public init() {}
}
/// 不定冠詞の、文を書くときの名前:
///
/// ```swift
/// A {
///   Phone()
/// }
/// ```
public typealias A = IndefiniteArticle
public struct The: _GeneralDeterminer {
  public static let _determiner = _Determiner.word("the")
  public init() {}
}

public struct My: _GeneralDeterminer {
  public static let _determiner = _Determiner.word("my")
  public init() {}
}
public struct Your: _GeneralDeterminer {
  public static let _determiner = _Determiner.word("your")
  public init() {}
}
public struct His: _GeneralDeterminer {
  public static let _determiner = _Determiner.word("his")
  public init() {}
}
public struct Her: _GeneralDeterminer {
  public static let _determiner = _Determiner.word("her")
  public init() {}
}
public struct Its: _GeneralDeterminer {
  public static let _determiner = _Determiner.word("its")
  public init() {}
}
public struct Our: _GeneralDeterminer {
  public static let _determiner = _Determiner.word("our")
  public init() {}
}
public struct Their: _GeneralDeterminer {
  public static let _determiner = _Determiner.word("their")
  public init() {}
}

public struct This: Determiner {
  public static let _determiner = _Determiner.word("this")
  public init() {}
}
public struct These: Determiner {
  public static let _determiner = _Determiner.word("these")
  public init() {}
}

/// 「昨夜」「先週」の last。時を表す名詞にだけ付きます: last night
///
/// 「最後の」という意味の last は形容詞で、ここにはありません。
public struct Last: Determiner {
  public static let _determiner = _Determiner.word("last")
  public init() {}
}

/// どの〜も。意味は「すべて」でも、文法では単数です: every phone is …
public struct Every: _SingularDeterminer {
  public static let _determiner = _Determiner.word("every")
  public init() {}
}
public struct Many: Determiner {
  public static let _determiner = _Determiner.word("many")
  public init() {}
}
public struct Much: Determiner {
  public static let _determiner = _Determiner.word("much")
  public init() {}
}
