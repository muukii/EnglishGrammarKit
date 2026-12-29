// 名詞を中心にしたまとまりの性質。
//
// 規則は protocol で、名詞の形は型で表します。形が規則に準拠していれば、その書き方ができます。
// 間違えやすい組み合わせは「利用できない準拠」として書き、理由をコンパイルエラーに出します。

// MARK: - 形

/// 名詞を中心にしたまとまりが、今どんな形をしているか。
///
/// 形ごとに、付けられるものが違います。
///
/// | 形 | 例 | 名詞句か | the / my | a | 形容詞 |
/// |---|---|---|---|---|---|
/// | ``NeedsDeterminer`` | phone | × | ○ | ○ | ○ |
/// | ``BarePlural`` | phones | ○ | ○ | × | ○ |
/// | ``Uncountable`` | water | ○ | ○ | × | ○ |
/// | ``Determined`` | the phone | ○ | × | × | ○ |
/// | ``Pronominal`` | she | ○ | × | × | × |
/// | ``ProperName`` | Emma | ○ | × | × | × |
/// | ``Indefinite`` | someone | ○ | × | × | × |
/// | ``Described`` | the phone that he left | ○ | × | × | × |
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public protocol NounForm: Sendable {}

/// 可算名詞の単数で、限定詞がまだない形: phone
///
/// - 正: `the phone` にしてから使う
/// - 誤: `She bought phone.`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public enum NeedsDeterminer: NounForm {}

/// 複数形で、限定詞がない形: phones
///
/// - 正: `She likes phones.`
/// - 誤: `She likes a phones.`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public enum BarePlural: NounForm {}

/// 不可算名詞で、限定詞がない形: water
///
/// - 正: `She likes water.`
/// - 誤: `She likes a water.`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public enum Uncountable: NounForm {}

/// 限定詞が付いた形: the phone, my phones, this water
///
/// - 正: `the old phone`（形容詞はまだ付く）
/// - 誤: `the my phone`（限定詞はもう付かない）
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public enum Determined: NounForm {}

/// 代名詞の形: she, it
///
/// - 正: `She left.`
/// - 誤: `The she left.`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public enum Pronominal: NounForm {}

/// 固有名詞の形: Emma
///
/// - 正: `Emma left.`
/// - 誤: `My Emma left.`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public enum ProperName: NounForm {}

/// 不定代名詞の形: someone, something
///
/// 関係代名詞の節や前置詞句は付きます。
///
/// - 正: `someone that she likes`
/// - 誤: `the someone` / `old someone`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public enum Indefinite: NounForm {}

/// 関係代名詞の節か to 不定詞で説明した形: the phone that he left, a book to read
///
/// 説明されている名詞句は、もう出来上がっています。限定詞も形容詞も、節より先に付けます。
///
/// - 正: `the old phone that he left`
///
/// 用語: このパッケージの名前です。どの語に修飾語（modifier）を付けられるかを、名前にしました。
///
/// 出典: [Grammatical modifier, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_modifier)
public enum Described: NounForm {}

// MARK: - 直接目的語になれるか

/// 第4文型の直接目的語になれる形。
///
/// 代名詞のときは、ふつう第3文型の give it to him にします。give him it と言う地域もありますが、
/// ここでは広く通じる形だけを通します。
///
/// - 正: `She gave him a book.` / `She gave it to him.`
/// - 誤: `She gave him it.`
///
/// 用語: このパッケージの名前です。give him it ではなく give it to him と言う、という規則をもとにしています。
///
/// 出典: ['Give it me!': pronominal ditransitives in English dialects, English Language & Linguistics](https://cambridge.org/core/journals/english-language-and-linguistics/article/give-it-me-pronominal-ditransitives-in-english-dialects/255096FCBA29EAEFC43DFA003143FA03)
public protocol DirectObjectForm: NounForm {}

extension BarePlural: DirectObjectForm {}
extension Uncountable: DirectObjectForm {}
extension Determined: DirectObjectForm {}
extension ProperName: DirectObjectForm {}
extension Indefinite: DirectObjectForm {}
extension Described: DirectObjectForm {}

@available(*, unavailable, message: "直接目的語が代名詞のときは、give it to him の形にします")
extension Pronominal: DirectObjectForm {}

// MARK: - 数

/// 文法上の数。単数か複数かです。
///
/// 用語: grammatical number（数）。文法の用語です。
///
/// 出典: [Grammatical number, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_number)
public protocol GrammaticalNumber: Sendable {}

/// 単数。不可算名詞も、文法では単数として扱います: The water **is** good.
///
/// - 正: `this phone`
/// - 誤: `these phone`
///
/// 用語: singular（単数）。文法の用語です。
///
/// 出典: [Grammatical number, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_number)
public enum Singular: GrammaticalNumber {}

/// 複数。
///
/// - 正: `these phones`
/// - 誤: `this phones`
///
/// 用語: plural（複数）。文法の用語です。
///
/// 出典: [Grammatical number, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_number)
public enum Plural: GrammaticalNumber {}

// MARK: - 人か物か

/// 名詞が指すのが人か物か。関係代名詞の who と which を分けます。
///
/// 用語: このパッケージの名前です。who と which の使い分けをもとにしています。名詞が指すものを referent（指示対象）と呼びます。
///
/// 出典: [Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)、[English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)
public protocol ReferentKind: Sendable {
  /// What a singular complement of this kind asks of its subject, and what a plural one asks.
  associatedtype _One: Sendable
  associatedtype _Many: Sendable
}

/// 人。関係代名詞は who か that です。
///
/// - 正: `the man who left`
/// - 誤: `the man which left`
///
/// 用語: このパッケージの名前です。who と which の使い分けをもとにしています。名詞が指すものを referent（指示対象）と呼びます。
///
/// 出典: [Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)、[English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)
public enum Person: ReferentKind {
  public typealias _One = _OnePerson
  public typealias _Many = _ManyPeople
}

/// 物や動物、場所など、人以外。関係代名詞は which か that です。
///
/// - 正: `the phone which he left`
/// - 誤: `the phone who he left`
///
/// 用語: このパッケージの名前です。who と which の使い分けをもとにしています。名詞が指すものを referent（指示対象）と呼びます。
///
/// 出典: [Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)、[English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)
public enum Thing: ReferentKind {
  public typealias _One = _AnySubject
  public typealias _Many = _AnySubject
}
