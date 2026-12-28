// 動詞を中心にしたまとまり。主語があれば節、なければ動詞句です。
//
//     Buy(object: Gift().a())                   動詞句（VerbPhrase）   buy a gift
//     Buy(subject: She(), object: Gift().a())   節（Clause）、文にもなる  She buys a gift.
//
// 名詞の側と、形がそろっています。
//
//     NounHeaded  DeterminedNoun  PluralNoun   ModifiedNoun
//     VerbHeaded  TensedVerb      ModalVerb    ModifiedVerb   PerfectVerb  NegatedVerb

/// 動詞の相。完了形は一度だけ付けられます。
public enum SimpleAspect {}
public enum PerfectAspect {}

/// 動詞の極性。否定は一度だけ付けられます。
public enum Affirmative {}
public enum Negative {}

/// 動詞を中心にしたまとまり。主語があれば節（``Clause``）、なければ動詞句（``VerbPhrase``）です。
///
/// - `Head`: 中心の動詞。付けられる前置詞などを決めます（``Verb``）。
/// - `Saturation`: 必要なものがそろっているか（``Saturation``）。
///
/// ないと壊れるもの（主語、目的語、補語）は `init` に渡します。
/// 外しても成り立つもの（副詞の働きをするもの）は modifier で付けます。
public protocol VerbHeaded<Head, Saturation>: Constituent, _SentencePart {
  associatedtype Head: Verb
  associatedtype Saturation: EnglishGrammarKit.Saturation
  associatedtype Aspect
  associatedtype Polarity
  associatedtype Body: VerbHeaded where Body.Head == Head, Body.Saturation == Saturation,
    Body.Aspect == Aspect, Body.Polarity == Polarity

  var body: Body { get }

  /// Implemented by the building blocks of this library. Types that provide `body` don't need it.
  func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause
}

extension VerbHeaded {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    body._resolve(in: environment)
  }

  public func _resolveParts(in environment: _GrammarEnvironment) -> _ResolvedParts {
    _ResolvedParts(first: _resolve(in: environment))
  }
}

/// A clause or a verb phrase that resolves by itself instead of having a `body`, like SwiftUI's `Text`.
public protocol _PrimitiveVerbHeaded: VerbHeaded where Body == Self {}
extension _PrimitiveVerbHeaded {
  public var body: Self { self }
}

/// 節。主語と動詞があるまとまりです。
///
/// - 独立節: それだけで文になれます（``Independent``）。He left the phone.
/// - 従属節: ほかの文の部品になります。いま書けるのは、名詞にかかる ``RelativeClause`` です。that he left
///
/// 節の `Saturation` を見ると、独立できるか、どこかが空いているかが分かります。
///
/// SwiftUIの `View` のように、`body` でほかの節を返して、自分の部品を作れます。
///
/// ```swift
/// struct MorningRoutine: Clause, Sentence {
///   var body: some Clause<EatVerb, Complete> { Eat(subject: She()).frequency(Always()) }
/// }
/// ```
public protocol Clause<Head, Saturation>: VerbHeaded where Saturation: HasSubject {}

/// 動詞句。動詞と、その目的語や補語、修飾語のまとまりです。主語はありません。
///
/// 1つでは文になりません。動名詞や不定詞（``VerbalPhrase``）にすると、ほかの文の部品になります。
///
/// - 正: `Gerund(Buy(object: Gift().plural()))` → buying gifts
/// - 誤: `Buy(object: Gift().plural()).render()` → 主語がない
public protocol VerbPhrase<Head, Saturation>: Phrase, VerbHeaded where Saturation: Nonfinite {}

// MARK: - 動詞にかかるもの

/// 副詞の働きをするものが付いた形: She **quickly** left.
///
/// ```swift
/// Leave(subject: She()).manner(Quickly())
/// // ModifiedVerb<VerbFrame<LeaveVerb, SV<She>, Complete>, Quickly>
/// ```
public struct ModifiedVerb<Content: VerbHeaded, Modifier: Adverbial>: _PrimitiveVerbHeaded {
  public typealias Aspect = Content.Aspect
  public typealias Polarity = Content.Polarity
  public typealias Head = Content.Head
  public typealias Saturation = Content.Saturation

  let content: Content
  let modifier: Modifier

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    var clause = content._resolve(in: environment)
    // What is attached belongs to this clause, so it sees the tense that the clause ended up with.
    environment.tense = clause.tense
    modifier._attach(to: &clause, in: environment)
    return clause
  }
}

extension ModifiedVerb: Clause where Content.Saturation: HasSubject {}
extension ModifiedVerb: VerbPhrase, Phrase where Content.Saturation: Nonfinite {}
extension ModifiedVerb: Sentence where Content.Saturation: Independent {}

extension VerbHeaded {
  func modified<M: Adverbial>(_ modifier: M) -> ModifiedVerb<Self, M> {
    ModifiedVerb(content: self, modifier: modifier)
  }
}
