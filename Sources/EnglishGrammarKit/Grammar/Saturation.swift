// 節や動詞句に、必要なものがそろっているか。
//
// 状態は型で、状態ごとにできることは protocol で表します。時制や否定は、ここではなく別の場所に入ります。

/// 節や動詞句に、必要なものがそろっているか。
///
/// | 状態 | 例 | 何か |
/// |---|---|---|
/// | ``Complete`` | he left the phone | 独立節。文になれる |
/// | ``Asked`` | did he leave the phone | 独立節。文になれる |
/// | ``MissingSubject`` | ▢ left the phone | 節。関係代名詞の節の中身 |
/// | ``MissingObject`` | he left ▢ | 節。関係代名詞の節の中身 |
/// | ``Subordinate`` | that he left | 従属節 |
/// | ``Subjectless`` | leave the phone | 動詞句 |
///
/// 用語: saturation（飽和）。言語学の用語を借りました。Frege が、足りないところのある概念に項が入ることを「飽和」にたとえたことによります。必要なものがそろった文を saturated と呼ぶ文法理論もあります。
///
/// 出典: [Pietroski, Lexicalizing and Combining](https://www.terpconnect.umd.edu/%7Epietro/research/papers/Lex&Comb.pdf)、[Levine & Meurers, Head-Driven Phrase Structure Grammar](https://wiki.eecs.yorku.ca/course_archive/2013-14/W/6339/_media/hpsg_linguistic_approach-formal_foundations.pdf)
public protocol Saturation: Sendable {}

// MARK: - 節

/// 主語のある状態。これなら節（``Clause``）です。
///
/// 空いた場所が主語でも、主語の場所はあるので節です: ▢ left
///
/// 用語: このパッケージの名前です。主語があれば節、なければ動詞句、という分け方をもとにしています。
///
/// 出典: [Clause, Wikipedia](https://en.wikipedia.org/wiki/Clause)、[Verb phrase, Wikipedia](https://en.wikipedia.org/wiki/Verb_phrase)
public protocol HasSubject: Saturation {}

/// 独立できる状態。それだけで文（``Sentence``）になれます。
///
/// - 正: `He left.`
/// - 誤: `that he left` / `buying gifts`
///
/// 用語: independent clause（独立節）。文法の用語です。
///
/// 出典: [Sentence clause structure, Wikipedia](https://en.wikipedia.org/wiki/Sentence_clause_structure)
public protocol Independent: HasSubject {}

/// 平叙文になれる状態。疑問文にしたり、and や but でほかの文につないだりできます。
///
/// - 正: `She is busy, but he can come.`
/// - 誤: `Is she busy, but he can come.`
///
/// 用語: このパッケージの名前です。平叙文（declarative sentence）を指します。
///
/// 出典: [Predicate (grammar), Wikipedia](https://en.wikipedia.org/wiki/Predicate_(grammar))
public protocol Statement: Independent {}

/// すべてそろった節。
///
/// - 正: `He left the phone.`
///
/// 用語: このパッケージの名前です。必要なものがそろっているか（``Saturation``）の段階です。
///
/// 出典: [Levine & Meurers, Head-Driven Phrase Structure Grammar](https://wiki.eecs.yorku.ca/course_archive/2013-14/W/6339/_media/hpsg_linguistic_approach-formal_foundations.pdf)
public enum Complete: Statement {}

/// 疑問文になった節。もう出来上がっているので、あとから場所を空けたり、もう一度疑問文にしたりはできません。
///
/// 時制や否定、副詞は、疑問文にしたあとでも付けられます。
///
/// - 正: `Does she talk about the movie?`
/// - 誤: `What does she talk about?` を、Yes / No の疑問文から作る
///
/// 用語: このパッケージの名前です。疑問文になったことを表します。
///
/// 出典: [Yes–no question, Wikipedia](https://en.wikipedia.org/wiki/Yes%E2%80%93no_question)
public enum Asked: Independent {}

/// 従属節になった状態。もう中身は変えられません: that he left
///
/// 用語: subordinate clause、dependent clause（従属節）。文法の用語です。
///
/// 出典: [Sentence clause structure, Wikipedia](https://en.wikipedia.org/wiki/Sentence_clause_structure)
public enum Subordinate: HasSubject {}

// MARK: - 動詞句

/// 主語のない状態。動詞句です。主語の後ろに続けると、節になります。
///
/// 用語: このパッケージの名前です。主語があれば節、なければ動詞句、という分け方をもとにしています。
///
/// 出典: [Clause, Wikipedia](https://en.wikipedia.org/wiki/Clause)、[Verb phrase, Wikipedia](https://en.wikipedia.org/wiki/Verb_phrase)
public protocol LacksSubject: _PredicateState {
  /// 主語を付けたときの、節の状態。
  associatedtype WithSubject
}

/// The states that `predicate` takes.
public protocol _PredicateState: Saturation {
  associatedtype WithSubject: HasSubject
}

@available(*, unavailable, message: "述語の中に、主語は書きません。主語は1つの節に1つだけです")
extension Complete: _PredicateState { public typealias WithSubject = Complete }
@available(*, unavailable, message: "述語の中に、主語は書きません。主語は1つの節に1つだけです")
extension Asked: _PredicateState { public typealias WithSubject = Complete }

/// The states of a predicate whose subject is a gap.
public protocol _GapPredicateState: Saturation {}
extension Subjectless: _GapPredicateState {}
@available(*, unavailable, message: "空いた場所は、1つの節に1つだけです")
extension SubjectlessMissingObject: _GapPredicateState {}
@available(*, unavailable, message: "空いた場所は、1つの節に1つだけです")
extension SubjectlessMissingComplement: _GapPredicateState {}
@available(*, unavailable, message: "空いた場所は、1つの節に1つだけです")
extension MissingPrepositionObject: _GapPredicateState {}

/// 主語だけがない状態。
///
/// - 正: She buys gifts.
///
///   ```swift
///   She {
///     Buy {
///       Gift().plural()
///     }
///   }
///   ```
/// - 正: Buying gifts is stressful.
///
///   ```swift
///   Gerund {
///     Buy {
///       Gift().plural()
///     }
///   }
///   ```
/// - 誤: `Buying gifts.` → 主語と、時制のある動詞がない
///
/// 用語: このパッケージの名前です。必要なものがそろっているか（``Saturation``）の段階です。
///
/// 出典: [Levine & Meurers, Head-Driven Phrase Structure Grammar](https://wiki.eecs.yorku.ca/course_archive/2013-14/W/6339/_media/hpsg_linguistic_approach-formal_foundations.pdf)
public enum Subjectless: LacksSubject {
  public typealias WithSubject = Complete
}

/// 形式主語を待っている動詞句: `be great to watch movies`
///
/// 主語にできるのは ``FormalIt`` だけです。動名詞や to 不定詞にもできません。
///
/// - 正: `It is great to watch movies.`
/// - 誤: `This is great to watch movies.`
///
/// 用語: このパッケージの名前です。形式主語（``FormalIt``）を待っていることを表します。
///
/// 出典: [Anticipatory It, The Editor's Manual](https://editorsmanual.com/articles/anticipatory-it-sentence-structure/)
public enum NeedsFormalSubject: LacksSubject {
  public typealias WithSubject = Complete
}

// MARK: - 1か所が空いた状態

/// 1か所が空いた節。関係代名詞や疑問詞が、空いた場所の代わりをします。
///
/// - 正: the phone that `he left ▢`
/// - 誤: the phone that `he left it` → 空いた場所がない
///
/// 用語: このパッケージの名前です。空所（``Gap``）のある節や動詞句を表します。
///
/// 出典: [Phillips & Wagers (2007), Relating Structure and Time in Linguistics and Psycholinguistics](http://www.colinphillips.net/wp-content/uploads/2014/08/phillipswagers2007.pdf)、[Relative clause, Wikipedia](https://en.wikipedia.org/wiki/Relative_clause)
public protocol Incomplete: HasSubject {
  /// 空いた場所に入るはずのもの。関係代名詞の節では、説明されている名詞句（先行詞）です。
  associatedtype Missing: Antecedent
}

/// 1か所が空いた、to 不定詞の中身。名詞にかかる to 不定詞になります。
///
/// 空いた場所が目的語なら「〜するための」、主語なら「〜してくれる」にあたります。
///
/// - 正: a book to `read ▢` / a friend to `▢ help me`
/// - 誤: a book to `read it` → 空いた場所がない
///
/// 用語: このパッケージの名前です。空所（``Gap``）のある、to 不定詞の関係詞節（infinitival relative clause、不定詞関係節）の中身です。学校文法では、名詞が意味上の主語や目的語になる、と説明します。
///
/// 出典: [English relative clauses, Wikipedia](https://en.wikipedia.org/wiki/English_relative_clauses)、[西前明「英語の不定詞関係節・目的節における空所の埋め込みの深さについて」](https://www.ls-japan.org/modules/documents/LSJpapers/meeting/154/154C.pdf)、[不定詞の形容詞的用法, 英語ナビ](https://eigonavi.jp/grammar/036/)
public protocol IncompleteInfinitive: Saturation {
  associatedtype Missing: Antecedent
}

/// 主語が空いた節: the man who `▢ left`
///
/// 用語: このパッケージの名前です。空所（``Gap``）のある節や動詞句を表します。
///
/// 出典: [Phillips & Wagers (2007), Relating Structure and Time in Linguistics and Psycholinguistics](http://www.colinphillips.net/wp-content/uploads/2014/08/phillipswagers2007.pdf)、[Relative clause, Wikipedia](https://en.wikipedia.org/wiki/Relative_clause)
public enum MissingSubject<Missing: Antecedent>: Incomplete, IncompleteInfinitive {}

/// 動詞の目的語が空いた節: the phone that `he left ▢`
///
/// 用語: このパッケージの名前です。空所（``Gap``）のある節や動詞句を表します。
///
/// 出典: [Phillips & Wagers (2007), Relating Structure and Time in Linguistics and Psycholinguistics](http://www.colinphillips.net/wp-content/uploads/2014/08/phillipswagers2007.pdf)、[Relative clause, Wikipedia](https://en.wikipedia.org/wiki/Relative_clause)
public enum MissingObject<Missing: Antecedent>: Incomplete {}

/// 補語が空いた節: what `it is ▢`
///
/// 用語: このパッケージの名前です。空所（``Gap``）のある節や動詞句を表します。
///
/// 出典: [Phillips & Wagers (2007), Relating Structure and Time in Linguistics and Psycholinguistics](http://www.colinphillips.net/wp-content/uploads/2014/08/phillipswagers2007.pdf)、[Relative clause, Wikipedia](https://en.wikipedia.org/wiki/Relative_clause)
public enum MissingComplement<Missing: Antecedent>: Incomplete {}

/// 目的語が空いた動詞句: a book to `read ▢`
///
/// 用語: このパッケージの名前です。空所（``Gap``）のある、to 不定詞の関係詞節（infinitival relative clause、不定詞関係節）の中身です。学校文法では、名詞が意味上の主語や目的語になる、と説明します。
///
/// 出典: [English relative clauses, Wikipedia](https://en.wikipedia.org/wiki/English_relative_clauses)、[西前明「英語の不定詞関係節・目的節における空所の埋め込みの深さについて」](https://www.ls-japan.org/modules/documents/LSJpapers/meeting/154/154C.pdf)、[不定詞の形容詞的用法, 英語ナビ](https://eigonavi.jp/grammar/036/)
public enum SubjectlessMissingObject<Missing: Antecedent>: LacksSubject, IncompleteInfinitive {
  public typealias WithSubject = MissingObject<Missing>
}

/// 補語が空いた動詞句: what it `is ▢`
///
/// 用語: このパッケージの名前です。空所（``Gap``）のある節や動詞句を表します。
///
/// 出典: [Phillips & Wagers (2007), Relating Structure and Time in Linguistics and Psycholinguistics](http://www.colinphillips.net/wp-content/uploads/2014/08/phillipswagers2007.pdf)、[Relative clause, Wikipedia](https://en.wikipedia.org/wiki/Relative_clause)
public enum SubjectlessMissingComplement<Missing: Antecedent>: LacksSubject {
  public typealias WithSubject = MissingComplement<Missing>
}

/// 前置詞の目的語が空いた状態: the table that `he left the phone on ▢`, music to `listen to ▢`
///
/// `Base` は、空く前の状態です。
///
/// 用語: このパッケージの名前です。空所（``Gap``）のある節や動詞句を表します。
///
/// 出典: [Phillips & Wagers (2007), Relating Structure and Time in Linguistics and Psycholinguistics](http://www.colinphillips.net/wp-content/uploads/2014/08/phillipswagers2007.pdf)、[Relative clause, Wikipedia](https://en.wikipedia.org/wiki/Relative_clause)
public enum MissingPrepositionObject<Base: Saturation, Missing: Antecedent>: Saturation {}

extension MissingPrepositionObject: HasSubject, Incomplete where Base == Complete {}
extension MissingPrepositionObject: LacksSubject, _PredicateState, IncompleteInfinitive where Base == Subjectless {
  public typealias WithSubject = MissingPrepositionObject<Complete, Missing>
}
