// 2つめの軸: どう働くか。
//
// 同じ「句」でも、文の中での働きは違います。準拠している protocol を見れば、用法の一覧になります。
//
//     struct ToInfinitive: VerbalPhrase, Nominal, Adjectival, Adverbial, Complement
//     // 名詞的用法、形容詞的用法、副詞的用法

/// 名詞の働きをするもの。主語や目的語になります。
///
/// 可算名詞の単数（phone）は、語としては名詞でも、まだこの働きはできません。限定詞が付いて名詞句になると働けます。
///
/// - 正: `The phone is old.` / `Buying gifts is stressful.` / `To see her is great.`
/// - 誤: `Phone is old.` → phone は名詞で、名詞句ではない
///
/// 用語: nominal（名詞的なもの）。文法の用語です。名詞句の別名としても使われます。ここでは、名詞の働きをするもの全部を指します。
///
/// 出典: [Noun phrase, Wikipedia](https://en.wikipedia.org/wiki/Noun_phrase)
public protocol Nominal: Constituent, _OrdinarySubject where ClauseState == Complete {
  /// 単数か複数か。動詞の形を決めます。句や節は単数として扱います。
  associatedtype Number: GrammaticalNumber
  /// 人か物か。
  associatedtype Referent: ReferentKind
}

/// 形容詞の働きをするもの。名詞にかかります。
///
/// 外しても、名詞句はそのまま使えます。
///
/// - 形容詞: the **old** phone
/// - 前置詞句: the phone **on the table**
/// - 関係代名詞の節: the phone **that he left**
/// - to 不定詞: a book **to read**
///
/// 用語: adjectival（形容詞的なもの）。文法の用語です。
///
/// 出典: [Grammatical modifier, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_modifier)
public protocol Adjectival: Constituent {
  func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment)
}

/// 副詞の働きをするもの。動詞にかかります。
///
/// 外しても、文はそのまま成り立ちます。
///
/// - 副詞: She **quickly** left.
/// - 前置詞句: She left **with him**.
/// - to 不定詞: She left **to see him**.
/// - 時を表す語句: She left **last night**.
///
/// 用語: adverbial（副詞的なもの、副詞要素）。文法の用語です。
///
/// 出典: [Adverbial, Wikipedia](https://en.wikipedia.org/wiki/Adverbial)
public protocol Adverbial: Constituent {
  func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment)
}

/// 補語になるもの。主語か目的語が「何であるか」「どうであるか」を説明します。
///
/// - 形容詞: She is **happy**.
/// - 名詞句: She is **a teacher**.
/// - 動名詞、to 不定詞: The problem is **to buy a gift**.
/// - 原形不定詞: She watched him **go**.
/// - 誤: `She looks happily.` → 副詞は補語にならない
///
/// 用語: complement（補語）。学校文法の用語です。今の言語学では、目的語なども complement に入れます。ここでは学校文法の補語です。
///
/// 出典: [Complement (linguistics), Wikipedia](https://en.wikipedia.org/wiki/Complement_(linguistics))
public protocol Complement: Constituent, _ComplementPosition {}

extension Complement where Self: Nominal {
  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement {
    .phrase(_resolveArgument(.objective, in: environment))
  }
}

/// 名詞の働きをするもののうち、前置詞の後ろに置けるもの。名詞句と動名詞です。
///
/// - 正: `She talked about buying a gift.`
/// - 誤: `She talked about to buy a gift.` → 前置詞の後ろの動詞は動名詞にする
///
/// 用語: object of the preposition（前置詞の目的語）。文法の用語です。前置詞の補部（complement）とも呼びます。
///
/// 出典: [Preposition and postposition, Wikipedia](https://en.wikipedia.org/wiki/Preposition_and_postposition)
public protocol PrepositionObject: Nominal {}

// MARK: - 文型の場所

/// Anything that can stand where a subject or an object goes: a ``Nominal``, or something unspoken.
public protocol _Argument: Sendable {
  func _resolveArgument(_ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment)
    -> _ResolvedNounPhrase
}

/// What a clause asks of its subject when this is the complement.
public protocol _DemandsSubject: Sendable {
  associatedtype _SubjectDemand: Sendable
}

/// Anything that can stand where a complement goes: a ``Complement`` or a ``Gap``.
public protocol _ComplementPosition: _DemandsSubject {
  func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement
}

/// 関係代名詞や疑問詞、to 不定詞の後ろに残る、空いた場所。
///
/// 名詞句ではないので、形容詞などは付けられません。型が先行詞を覚えているので、
/// 節を入れ子にしたとき、別の名詞の場所と取り違えるとコンパイルできません。
///
/// - 正: the phone that he left ▢
/// - 誤: the phone that he left it
///
/// 用語: gap（空所）。言語学の用語です。空所に対応する語句は filler と呼びます。だれが最初に gap と呼んだかは、未確認です。
///
/// 出典: [Phillips & Wagers (2007), Relating Structure and Time in Linguistics and Psycholinguistics](http://www.colinphillips.net/wp-content/uploads/2014/08/phillipswagers2007.pdf)、[Relative clause, Wikipedia](https://en.wikipedia.org/wiki/Relative_clause)、[西前明「英語の不定詞関係節・目的節における空所の埋め込みの深さについて」](https://www.ls-japan.org/modules/documents/LSJpapers/meeting/154/154C.pdf)
public struct Gap<Missing: Antecedent>: SubjectPosition, _ComplementPosition {
  public typealias _SubjectDemand = _AnySubject
  public typealias ClauseState = MissingSubject<Missing>

  init() {}

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase { .gap(in: environment) }

  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement {
    .phrase(.gap(in: environment))
  }
}

/// 空いた場所に入るもの。関係代名詞なら先行詞、疑問詞なら尋ねているものです。
///
/// 用語: antecedent（先行詞）。文法の用語です。ここでは少し広く、疑問詞が尋ねているものも指します。
///
/// 出典: [Antecedent (grammar), Wikipedia](https://en.wikipedia.org/wiki/Antecedent_(grammar))、[Relative clause, Wikipedia](https://en.wikipedia.org/wiki/Relative_clause)
public protocol Antecedent: Sendable {
  associatedtype Number: GrammaticalNumber
  associatedtype Referent: ReferentKind
}

/// 言わない主語。動詞句の、意味上の主語です。
///
/// - 正: `Buying gifts is stressful.`（だれが買うかは言っていない）
///
/// 用語: このパッケージの名前です。意味上の主語、言わない主語（understood subject）を指します。言語学では、PRO という見えない代名詞を置く分析もあります。
///
/// 出典: [Control (linguistics), Wikipedia](https://en.wikipedia.org/wiki/Control_(linguistics))、[Infinitive, Wikipedia](https://en.wikipedia.org/wiki/Infinitive)
public struct Unspoken: SubjectPosition {
  public typealias ClauseState = Complete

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
///
/// 用語: 形式主語の it。英語では anticipatory it や dummy pronoun と呼びます。FormalIt は、このパッケージの名前です。
///
/// 出典: [Anticipatory It, The Editor's Manual](https://editorsmanual.com/articles/anticipatory-it-sentence-structure/)、[Dummy pronoun, Wikipedia](https://en.wikipedia.org/wiki/Dummy_pronoun)
public struct FormalIt: Word, SubjectPosition {
  public typealias ClauseState = Complete

  public init() {}

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase { .formalSubject }
}

extension SubjectPosition where Self == FormalIt {
  /// `FormalIt()` と同じです: `Be(subject: .formalIt, …)`
  public static var formalIt: Self { FormalIt() }
}
