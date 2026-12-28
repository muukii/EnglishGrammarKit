/// 形容詞や前置詞句、関係代名詞の節で説明できる形。代名詞と人の名前にはできません。
///
/// - 正: `the old phone` / `the phone on the table`
/// - 誤: `old she` / `Mu that left`
public protocol DescribableForm: NounForm {}

extension NeedsDeterminer: DescribableForm {}
extension BarePlural: DescribableForm {}
extension Uncountable: DescribableForm {}
extension Determined: DescribableForm {}

@available(*, unavailable, message: "代名詞に形容詞や関係代名詞の節は付きません")
extension Pronominal: DescribableForm {}

@available(*, unavailable, message: "人の名前に形容詞や関係代名詞の節は付けません")
extension ProperName: DescribableForm {}

/// 形容詞を置ける場所。
///
/// 名詞の前に置くのを限定用法、補語にするのを叙述用法と呼びます。
public protocol AdjectivePosition: Sendable {}

/// 限定用法でも叙述用法でも使える形容詞。ほとんどの形容詞がこれです。
///
/// - 正: `a busy man` / `He is busy.`
public enum AnyPosition: AdjectivePosition {}

/// 叙述用法だけの形容詞: asleep, awake, afraid
///
/// - 正: `The child is asleep.`
/// - 誤: `the asleep child`
public enum PredicateOnly: AdjectivePosition {}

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

extension NounPhrase where Form: DescribableForm {
  /// 名詞の前に形容詞を置きます（限定用法）。
  public func adjective(_ adjective: Adjective<AnyPosition>) -> some NounPhrase<Form, Number, Referent> {
    attaching(Form.self) { phrase, _ in phrase.adjectives.append(adjective.lexeme) }
  }

  @available(*, unavailable, message: "asleep / awake / afraid は名詞の前に置けません。be などの補語にします")
  public func adjective(_ adjective: Adjective<PredicateOnly>) -> some NounPhrase<Form, Number, Referent> { self }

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
