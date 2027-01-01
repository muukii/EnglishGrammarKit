/// 関係代名詞の節や to 不定詞で、後ろから説明できる形。人称代名詞と固有名詞にはできません。
///
/// - 正: `the phone that he left` / `someone that she likes`
/// - 誤: `Emma that left`
///
/// 用語: このパッケージの名前です。どの語に修飾語（modifier）を付けられるかを、名前にしました。
///
/// 出典: [Grammatical modifier, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_modifier)
public protocol DescribableForm: NounForm {}

extension NeedsDeterminer: DescribableForm {}
extension BarePlural: DescribableForm {}
extension Uncountable: DescribableForm {}
extension Determined: DescribableForm {}
extension Indefinite: DescribableForm {}
extension Described: DescribableForm {}

@available(*, unavailable, message: "代名詞に形容詞や関係代名詞の節は付きません")
extension Pronominal: DescribableForm {}

@available(*, unavailable, message: "固有名詞に形容詞や関係代名詞の節は付けません")
extension ProperName: DescribableForm {}

/// 前置詞句で、後ろから説明できる形。
///
/// - 正: `the phone on the table` / `someone from the city`
/// - 誤: `she on the table`
///
/// 用語: このパッケージの名前です。どの語に修飾語（modifier）を付けられるかを、名前にしました。
///
/// 出典: [Grammatical modifier, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_modifier)
public protocol TakesPrepositionalPhrase: NounForm {}

extension NeedsDeterminer: TakesPrepositionalPhrase {}
extension BarePlural: TakesPrepositionalPhrase {}
extension Uncountable: TakesPrepositionalPhrase {}
extension Determined: TakesPrepositionalPhrase {}
extension Indefinite: TakesPrepositionalPhrase {}

@available(*, unavailable, message: "代名詞を、前置詞句で後ろから説明することは、ふつうできません")
extension Pronominal: TakesPrepositionalPhrase {}

@available(*, unavailable, message: "固有名詞を、前置詞句で後ろから説明することは、ふつうできません")
extension ProperName: TakesPrepositionalPhrase {}

@available(*, unavailable, message: "名詞にかかる前置詞句は、that の節や to 不定詞より先に付けます。節の中の動詞にかけるなら、節の中に書きます")
extension Described: TakesPrepositionalPhrase {}

/// 名詞の前に形容詞を置ける形。
///
/// - 正: `the old phone`
/// - 誤: `old she` / `old someone`
///
/// 用語: このパッケージの名前です。どの語に修飾語（modifier）を付けられるかを、名前にしました。
///
/// 出典: [Grammatical modifier, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_modifier)
public protocol TakesAdjective: NounForm {}

extension NeedsDeterminer: TakesAdjective {}
extension BarePlural: TakesAdjective {}
extension Uncountable: TakesAdjective {}
extension Determined: TakesAdjective {}

@available(*, unavailable, message: "代名詞に形容詞や関係代名詞の節は付きません")
extension Pronominal: TakesAdjective {}

@available(*, unavailable, message: "固有名詞に形容詞や関係代名詞の節は付けません")
extension ProperName: TakesAdjective {}

@available(*, unavailable, message: "someone / something の前に形容詞は置けません。後ろに置きます: something good")
extension Indefinite: TakesAdjective {}

@available(*, unavailable, message: "形容詞は、that の節や to 不定詞より先に付けます: The { Phone().old() }.that { … }")
extension Described: TakesAdjective {}

// MARK: - 形容詞

/// 形容詞句。形容詞を中心にしたまとまりで、補語の働きをします: tall, **very tall**, **as tall as she is**
///
/// 1語でも句になれるので、``Adjective`` はすべて形容詞句です。程度が付いたものは ``Graded`` です。
///
/// 用語: adjective phrase（形容詞句）。文法の用語です。
///
/// 出典: [English adjectives, Wikipedia](https://en.wikipedia.org/wiki/English_adjectives)
public protocol AdjectivePhrase: Phrase, Complement where _SubjectDemand == _AnySubject {}

/// 形容詞。補語の働き（叙述用法）をします。名詞の前にも置けるものは ``AttributiveAdjective`` です。
///
/// 単語は1語が1つの型です。
///
/// ```swift
/// struct Heavy: AttributiveAdjective { static let form = AdjectiveForm("heavy", .size) }
/// struct Alone: Adjective { static let form = AdjectiveForm("alone", .opinion) }
/// ```
///
/// - 正: `He is busy.` / `The child is asleep.`
/// - 誤: `He is busily.`
///
/// 辞書のラベル: `[after verb]`。``AttributiveAdjective`` ではない asleep などのラベルです。出典は未確認です（<doc:DictionaryLabels>）。
///
/// 用語: adjective（形容詞）。文法の用語です。
///
/// 出典: [English adjectives, Wikipedia](https://en.wikipedia.org/wiki/English_adjectives)
public protocol Adjective: Word, AdjectivePhrase {
  static var form: AdjectiveForm { get }
}

extension Adjective {
  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement {
    .adjective(Self.form, nil)
  }
}

/// 名詞にかかる働き（限定用法）もできる形容詞。ほとんどの形容詞がこれです。
///
/// 補語にだけ使う（叙述用法だけの）asleep / awake / afraid は、準拠していません。
///
/// - 正: `a busy man` / `He is busy.`
/// - 誤: `the asleep child`
///
/// 用語: attributive adjective（限定用法の形容詞）。文法の用語です。補語になる使い方は predicative（叙述用法）と呼びます。
///
/// 出典: [English adjectives, Wikipedia](https://en.wikipedia.org/wiki/English_adjectives)
public protocol AttributiveAdjective: Adjective, Adjectival {}

extension AttributiveAdjective {
  public func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment) {
    phrase.adjectives.append((Self.form, nil))
  }
}

/// 「〜することは…だ」と、行為の評価に使える形容詞: good, great, stressful
///
/// 形式主語の it と一緒に使えます。人の気持ちや状態を表す形容詞は使えません。
/// 日本語の「〜できてうれしい」につられて間違えやすい所です。
///
/// - 正: `It is great to see you.` / `I am happy to see you.`
/// - 誤: `It is happy to see you.`
///
/// 用語: このパッケージの名前です。it is … to の形で使える形容詞を、意味で分けたものです。
///
/// 出典: [Infinitives, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/infinitives?page=1)、[Anticipatory It, The Editor's Manual](https://editorsmanual.com/articles/anticipatory-it-sentence-structure/)
public protocol DescribesAction: Adjective, _ActionDescription {}

/// A ``DescribesAction``, or one with a degree word: "it is very great to …"
public protocol _ActionDescription: AdjectivePhrase {}

/// 「〜することが、できる・必要だ」と、行為の可能性や必要を言う形容詞: possible, necessary
///
/// 「できるかぎり」「必要なだけ」のように、どのくらいかの基準になれます。
///
/// - 正: `as soon as possible` / `as soon as it is possible`
/// - 誤: `as soon as great`
///
/// 用語: このパッケージの名前です。it is … to の形で使える形容詞を、意味で分けたものです。
///
/// 出典: [Infinitives, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/infinitives?page=1)、[Anticipatory It, The Editor's Manual](https://editorsmanual.com/articles/anticipatory-it-sentence-structure/)
public protocol DescribesPossibility: DescribesAction {}

/// 形容詞の種類。いくつも並べるときの順番です。
///
/// 絶対の規則ではなく、ふつうの順番です。書いた順番に関係なく、この順に並べ直します。
///
/// - 正: `a beautiful big old black dog`
/// - 誤: `a black old big beautiful dog`
///
/// 用語: このパッケージの名前です。形容詞の順番（adjective order）の分類です。
///
/// 出典: [Adjective order, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/adjective-order)
public enum AdjectiveCategory: Int, Sendable, Hashable {
  /// 意見: good, beautiful
  case opinion
  /// 大きさ: big, small
  case size
  /// 新しさ: old, new
  case age
  /// 色: red, black
  case color
}

extension NounHeaded where Form: TakesAdjective {
  /// 名詞の前に形容詞を置きます（限定用法）。
  public func adjective<A: AttributiveAdjective>(_ adjective: A) -> ModifiedNoun<Self, A> { modified(adjective) }

  /// 程度の語が付いた形容詞は句なので、`{ }` の中に書きます。
  ///
  /// - 正: very old phone
  ///
  ///   ```swift
  ///   Phone().adjective {
  ///     Old().degree {
  ///       Very()
  ///     }
  ///   }
  ///   ```
  public func adjective<A, W>(_ adjective: () -> Graded<A, W>) -> ModifiedNoun<Self, Graded<A, W>>
  where Graded<A, W>: AdjectivePhrase & Adjectival { modified(adjective()) }

  public func good() -> ModifiedNoun<Self, Good> { modified(Good()) }
  public func great() -> ModifiedNoun<Self, Great> { modified(Great()) }
  public func beautiful() -> ModifiedNoun<Self, Beautiful> { modified(Beautiful()) }
  public func interesting() -> ModifiedNoun<Self, Interesting> { modified(Interesting()) }
  public func big() -> ModifiedNoun<Self, Big> { modified(Big()) }
  public func small() -> ModifiedNoun<Self, Small> { modified(Small()) }
  public func old() -> ModifiedNoun<Self, Old> { modified(Old()) }
  public func new() -> ModifiedNoun<Self, New> { modified(New()) }
  public func young() -> ModifiedNoun<Self, Young> { modified(Young()) }
  public func red() -> ModifiedNoun<Self, Red> { modified(Red()) }
  public func blue() -> ModifiedNoun<Self, Blue> { modified(Blue()) }
  public func black() -> ModifiedNoun<Self, Black> { modified(Black()) }
}

// 限定詞が付いたあとでも、限定詞の内側に入ります: an [old phone]
extension DeterminedNoun {
  public func adjective<A: AttributiveAdjective>(_ adjective: A) -> DeterminedNoun<ModifiedNoun<Content, A>, D> { inserting(adjective) }
  public func adjective<A, W>(_ adjective: () -> Graded<A, W>) -> DeterminedNoun<ModifiedNoun<Content, Graded<A, W>>, D>
  where Graded<A, W>: AdjectivePhrase & Adjectival { inserting(adjective()) }

  public func good() -> DeterminedNoun<ModifiedNoun<Content, Good>, D> { inserting(Good()) }
  public func great() -> DeterminedNoun<ModifiedNoun<Content, Great>, D> { inserting(Great()) }
  public func beautiful() -> DeterminedNoun<ModifiedNoun<Content, Beautiful>, D> { inserting(Beautiful()) }
  public func interesting() -> DeterminedNoun<ModifiedNoun<Content, Interesting>, D> { inserting(Interesting()) }
  public func big() -> DeterminedNoun<ModifiedNoun<Content, Big>, D> { inserting(Big()) }
  public func small() -> DeterminedNoun<ModifiedNoun<Content, Small>, D> { inserting(Small()) }
  public func old() -> DeterminedNoun<ModifiedNoun<Content, Old>, D> { inserting(Old()) }
  public func new() -> DeterminedNoun<ModifiedNoun<Content, New>, D> { inserting(New()) }
  public func young() -> DeterminedNoun<ModifiedNoun<Content, Young>, D> { inserting(Young()) }
  public func red() -> DeterminedNoun<ModifiedNoun<Content, Red>, D> { inserting(Red()) }
  public func blue() -> DeterminedNoun<ModifiedNoun<Content, Blue>, D> { inserting(Blue()) }
  public func black() -> DeterminedNoun<ModifiedNoun<Content, Black>, D> { inserting(Black()) }
}
