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

// MARK: - 形容詞

/// 形容詞。補語になれます。名詞の前にも置けるものは ``AttributiveAdjective`` です。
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
public protocol Adjective: Complement {
  static var form: AdjectiveForm { get }
}

extension Adjective {
  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement {
    .adjective(Self.form)
  }
}

/// 名詞の前にも置ける形容詞（限定用法）。ほとんどの形容詞がこれです。
///
/// 補語にだけ使う（叙述用法だけの）asleep / awake / afraid は、準拠していません。
///
/// - 正: `a busy man` / `He is busy.`
/// - 誤: `the asleep child`
public protocol AttributiveAdjective: Adjective, NounModifier {}

extension AttributiveAdjective {
  public func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment) {
    phrase.adjectives.append(Self.form)
  }
}

/// 「〜することは…だ」と、行為の評価に使える形容詞: good, great, stressful
///
/// 形式主語の it と一緒に使えます。人の気持ちや状態を表す形容詞は使えません。
/// 日本語の「〜できてうれしい」につられて間違えやすい所です。
///
/// - 正: `It is great to see you.` / `I am happy to see you.`
/// - 誤: `It is happy to see you.`
public protocol DescribesAction: Adjective {}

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

extension NounPhrase where Form: TakesAdjective {
  /// 名詞の前に形容詞を置きます（限定用法）。
  public func adjective<A: AttributiveAdjective>(_ adjective: A) -> ModifiedNoun<Self, A> { modified(adjective) }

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
