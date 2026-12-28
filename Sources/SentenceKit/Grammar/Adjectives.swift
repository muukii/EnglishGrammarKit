/// 前置詞句や関係代名詞の節で、後ろから説明できる形。人称代名詞と人の名前にはできません。
///
/// - 正: `the phone on the table` / `someone that she likes`
/// - 誤: `Mu that left`
public protocol DescribableForm: NounForm {}

extension NeedsDeterminer: DescribableForm {}
extension BarePlural: DescribableForm {}
extension Uncountable: DescribableForm {}
extension Determined: DescribableForm {}
extension Indefinite: DescribableForm {}

@available(*, unavailable, message: "代名詞に形容詞や関係代名詞の節は付きません")
extension Pronominal: DescribableForm {}

@available(*, unavailable, message: "人の名前に形容詞や関係代名詞の節は付けません")
extension ProperName: DescribableForm {}

@available(*, unavailable, message: "動名詞に形容詞や関係代名詞の節は付きません。様子は副詞で説明します")
extension GerundForm: DescribableForm {}

/// 名詞の前に形容詞を置ける形。
///
/// - 正: `the old phone`
/// - 誤: `old she` / `old someone`
public protocol TakesAdjective: NounForm {}

extension NeedsDeterminer: TakesAdjective {}
extension BarePlural: TakesAdjective {}
extension Uncountable: TakesAdjective {}
extension Determined: TakesAdjective {}

@available(*, unavailable, message: "代名詞に形容詞や関係代名詞の節は付きません")
extension Pronominal: TakesAdjective {}

@available(*, unavailable, message: "人の名前に形容詞や関係代名詞の節は付けません")
extension ProperName: TakesAdjective {}

@available(*, unavailable, message: "someone / something の前に形容詞は置けません。後ろに置きます: something good")
extension Indefinite: TakesAdjective {}

@available(*, unavailable, message: "動名詞に形容詞や関係代名詞の節は付きません。様子は副詞で説明します")
extension GerundForm: TakesAdjective {}

/// 形容詞を置ける場所。
///
/// 名詞の前に置くのを限定用法、補語にするのを叙述用法と呼びます。
public protocol AdjectivePosition: Sendable {}

/// 名詞の前に置ける形容詞（限定用法）。
///
/// - 正: `a busy man`
/// - 誤: `the asleep child`
public protocol BeforeNoun: AdjectivePosition {}

/// 「〜することは…だ」と、行為の評価に使える形容詞。形式主語の it と一緒に使えます。
///
/// 人の気持ちや状態を表す形容詞は使えません。日本語の「〜できてうれしい」につられて間違えやすい所です。
///
/// - 正: `It is great to see you.` / `I am happy to see you.`
/// - 誤: `It is happy to see you.`
public protocol DescribesAction: AdjectivePosition {}

/// 限定用法でも叙述用法でも使える形容詞。ほとんどの形容詞がこれです。
///
/// - 正: `a busy man` / `He is busy.`
public enum AnyPosition: BeforeNoun {}

/// 限定用法でも叙述用法でも使え、行為の評価にも使える形容詞: good, great, stressful
///
/// - 正: `a good movie` / `The movie is good.` / `It is good to talk.`
public enum Evaluative: BeforeNoun, DescribesAction {}

/// 叙述用法だけの形容詞: asleep, awake, afraid
///
/// - 正: `The child is asleep.`
/// - 誤: `the asleep child`
public enum PredicateOnly: AdjectivePosition {}

@available(*, unavailable, message: "asleep / awake / afraid は名詞の前に置けません。be などの補語にします")
extension PredicateOnly: BeforeNoun {}

@available(*, unavailable, message: "it is … to の … に、人の気持ちや状態は入りません。happy なら I am happy to … とします")
extension AnyPosition: DescribesAction {}

@available(*, unavailable, message: "it is … to の … に、人の気持ちや状態は入りません。afraid なら I am afraid to … とします")
extension PredicateOnly: DescribesAction {}

/// 形容詞。`Position` で、置ける場所が決まります。
///
/// ```swift
/// extension Adjective<AnyPosition> { static var heavy: Self { Self("heavy", .size) } }
/// extension Adjective<PredicateOnly> { static var alone: Self { Self("alone", .opinion) } }
/// ```
public struct Adjective<Position: AdjectivePosition>: Sendable, Hashable {
  let lexeme: AdjectiveLexeme

  public init(_ text: String, _ category: AdjectiveCategory, sound: InitialSound? = nil) {
    lexeme = AdjectiveLexeme(word: Word(text, sound: sound), category: category)
  }
}

/// 形容詞の種類。いくつも並べるときの順番です。
///
/// 絶対の規則ではなく、ふつうの順番です。書いた順番に関係なく、この順に並べ直します。
///
/// - 正: `a beautiful big old black dog`
/// - 誤: `a black old big beautiful dog`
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

struct AdjectiveLexeme: Sendable, Hashable {
  let word: Word
  let category: AdjectiveCategory
}

extension NounPhrase where Form: TakesAdjective {
  /// 名詞の前に形容詞を置きます（限定用法）。
  public func adjective<P: BeforeNoun>(_ adjective: Adjective<P>) -> some NounPhrase<Form, Number, Referent> {
    attaching(Form.self) { phrase, _ in phrase.adjectives.append(adjective.lexeme) }
  }

  public func good() -> some NounPhrase<Form, Number, Referent> { adjective(.good) }
  public func beautiful() -> some NounPhrase<Form, Number, Referent> { adjective(.beautiful) }
  public func interesting() -> some NounPhrase<Form, Number, Referent> { adjective(.interesting) }
  public func big() -> some NounPhrase<Form, Number, Referent> { adjective(.big) }
  public func small() -> some NounPhrase<Form, Number, Referent> { adjective(.small) }
  public func old() -> some NounPhrase<Form, Number, Referent> { adjective(.old) }
  public func new() -> some NounPhrase<Form, Number, Referent> { adjective(.new) }
  public func young() -> some NounPhrase<Form, Number, Referent> { adjective(.young) }
  public func red() -> some NounPhrase<Form, Number, Referent> { adjective(.red) }
  public func blue() -> some NounPhrase<Form, Number, Referent> { adjective(.blue) }
  public func black() -> some NounPhrase<Form, Number, Referent> { adjective(.black) }
}
