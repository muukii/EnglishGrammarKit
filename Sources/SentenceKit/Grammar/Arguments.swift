// 項。主語や目的語など、文型の決まった場所に入るものです。

/// 項。主語、目的語、補語の場所に入るものです。
///
/// ふつうは名詞句です。関係代名詞の節では、1か所が ``Gap`` になります。
public protocol Argument: Sendable {
  func _resolveArgument(_ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment)
    -> _ResolvedNounPhrase
}

/// 関係代名詞や疑問詞が抜けたあとの、空いた場所。
///
/// 名詞句ではないので、形容詞などは付けられません。型が先行詞を覚えているので、
/// 節を入れ子にしたとき、別の名詞の場所と取り違えるとコンパイルできません。
public struct Gap<Missing: Antecedent>: Argument {
  init() {}

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase { .gap(in: environment) }
}

/// 空いた場所に入るもの。関係代名詞なら先行詞、疑問詞なら尋ねているものです。
public protocol Antecedent: Sendable {
  associatedtype Number: GrammaticalNumber
  associatedtype Referent: ReferentKind
}

/// 言わない主語。to 不定詞や動名詞の主語です。
///
/// - 正: `Buying gifts is stressful.`（だれが買うかは言っていない）
public struct Unspoken: Argument {
  init() {}

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase { .unspoken }
}

/// 形式主語の it。本当の主語が長いとき、文の頭に置きます。
///
/// 「それ」という意味はありません。代名詞の ``It`` とは別の型です。
///
/// - 正: `It is great to watch movies.`
/// - 誤: `This is great to watch movies.`
public struct FormalIt: Argument {
  public init() {}

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase { .formalSubject }
}
