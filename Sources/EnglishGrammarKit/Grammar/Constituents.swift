// 1つめの軸: それは何か。大きさの順に、語、句、節、文です。
//
//     Constituent
//     ├─ Word        語   Noun, Verb, Adjective, Adverb, Preposition …
//     ├─ Phrase      句   NounPhrase, PrepositionalPhrase, VerbPhrase, VerbalPhrase
//     ├─ Clause      節   主語と動詞があるまとまり
//     └─ Sentence    文   節1つ（単文）か、つないだもの（重文）
//
// 2つめの軸（どう働くか）は、Functions.swift にあります。

/// 文を作る部品。語、句、節、文のどれかです。
///
/// 小さいものを組み合わせると、大きいものになります。どの大きさかは、準拠している protocol で分かります。
///
/// | 大きさ | protocol | 例 |
/// |---|---|---|
/// | 語 | ``Word`` | phone, buy, old |
/// | 句 | ``Phrase`` | the old phone, on the table |
/// | 節 | ``Clause`` | he left the phone |
/// | 文 | ``Sentence`` | He left the phone. |
///
/// 同じ部品が、文の中でどう働くかは別の話です。それは ``Nominal`` ``Adjectival`` ``Adverbial`` ``Complement`` で表します。
///
/// 用語: constituent（構成素）。言語学の用語です。
///
/// 出典: [Constituent (linguistics), Wikipedia](https://en.wikipedia.org/wiki/Constituent_(linguistics))
public protocol Constituent: Sendable {}

/// 語。文を作る、いちばん小さい部品です。
///
/// 品詞ごとに protocol があります。1つの単語が、1つの型です。
///
/// ```swift
/// struct Phone: CountableNoun, RefersToThing { … }   // 名詞
/// struct BuyVerb: BuyTypeVerb { … }                  // 動詞
/// struct Old: AttributiveAdjective { … }             // 形容詞
/// ```
///
/// 用語: word（語）。文法の用語です。
///
/// 出典: [The Grammatical Hierarchy: Words, Phrases, Clauses, and Sentences, UCL Internet Grammar of English](https://www.ucl.ac.uk/internet-grammar/clauses/xclau7.htm)
public protocol Word: Constituent {}

/// 句。いくつかの語が集まって、1つの品詞のように働くまとまりです。主語と動詞の組はありません。
///
/// - 名詞句: ``NounPhrase`` — the old phone
/// - 前置詞句: ``PrepositionalPhrase`` — on the table
/// - 動詞句: ``VerbPhrase`` — buy gifts
/// - 準動詞の句: ``VerbalPhrase`` — to buy gifts, buying gifts
///
/// 1語でも句になれます。music や she は、1語で名詞句です。
///
/// 用語: phrase（句）。文法の用語です。
///
/// 出典: [The Grammatical Hierarchy: Words, Phrases, Clauses, and Sentences, UCL Internet Grammar of English](https://www.ucl.ac.uk/internet-grammar/clauses/xclau7.htm)
public protocol Phrase: Constituent {}

/// 文。言い切れるまとまりです。`render()` で英文と木にできます。
///
/// - 単文: 独立した節が1つ。He left.
/// - 重文: 対等な節を and や but でつないだもの（``CompoundSentence``）。He left, but she came.
/// - 複文: 節の中に、``RelativeClause`` などの従属節が入ったもの。I like the phone that he left.
///   間接疑問文（``IndirectQuestion``）も従属節です。I know what he left.
///
/// 節が文になれるのは、必要なものがすべてそろったときだけです（``Independent``）。
///
/// - 正: `She bought a gift.`
/// - 誤: `Buying a gift.` → 主語と、時制を持てる動詞がない
///
/// 用語: sentence（文）。文法の用語です。
///
/// 出典: [The Grammatical Hierarchy: Words, Phrases, Clauses, and Sentences, UCL Internet Grammar of English](https://www.ucl.ac.uk/internet-grammar/clauses/xclau7.htm)
public protocol Sentence: Constituent {
  /// 英文と木を作ります。
  func render() -> Rendering
}
