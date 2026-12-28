/// 節。動詞と、それにかかるものすべてです。
///
/// - `Head`: 中心の動詞。付けられる前置詞などを決めます（``Verb``）。
/// - `Saturation`: 必要なものがそろっているか（``Saturation``）。
///
/// ないと文が壊れるもの（主語、目的語、補語）は `init` に渡します。
/// 外しても文が成り立つもの（副詞、前置詞句）は modifier で付けます。
///
/// SwiftUIの `View` のように、`body` でほかの節を返して、自分の部品を作れます。
public protocol Clause<Head, Saturation>: SentencePart {
  associatedtype Head: Verb
  associatedtype Saturation: SentenceKit.Saturation
  associatedtype Body: Clause where Body.Head == Head, Body.Saturation == Saturation

  var body: Body { get }

  /// Implemented by the building blocks of this library. Types that provide `body` don't need it.
  func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause
}

extension Clause {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    body._resolve(in: environment)
  }

  public func _resolveParts(in environment: _GrammarEnvironment) -> _ResolvedParts {
    _ResolvedParts(first: _resolve(in: environment))
  }
}

/// A clause that resolves by itself instead of having a `body`, like SwiftUI's `Text`.
public protocol _PrimitiveClause: Clause where Body == Self {}
extension _PrimitiveClause {
  public var body: Self { self }
}

// MARK: - 節にかかるもの

/// 節にかかる語や句。時制、完了形、否定、副詞、前置詞句、目的の to 不定詞です。
///
/// 節がそろっているかどうかは変えません。
public protocol ClauseModifier: Sendable {
  func _update(_ environment: inout _GrammarEnvironment)
  func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment)
}

extension ClauseModifier {
  public func _update(_ environment: inout _GrammarEnvironment) {}
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {}
}

/// 副詞や時制などが付いた節: She **quickly** left.
///
/// ```swift
/// Leave(subject: She()).tense(Past())
/// // ModifiedClause<VerbClause<LeaveVerb, SV<She>, Complete>, Past<NoTime>>
/// ```
public struct ModifiedClause<Content: Clause, Modifier: ClauseModifier>: _PrimitiveClause {
  public typealias Head = Content.Head
  public typealias Saturation = Content.Saturation

  let content: Content
  let modifier: Modifier

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    modifier._update(&environment)
    var clause = content._resolve(in: environment)
    // What is attached belongs to this clause, so it sees the tense that the clause ended up with.
    environment.tense = clause.tense
    modifier._attach(to: &clause, in: environment)
    return clause
  }
}

extension Clause {
  func modified<M: ClauseModifier>(_ modifier: M) -> ModifiedClause<Self, M> {
    ModifiedClause(content: self, modifier: modifier)
  }
}

// MARK: - 足りないものがあるか

/// 節に必要なものがそろっているか。
///
/// 主語や目的語に ``Gap`` を渡すと、そこが空いた節になります。文になれるのは ``Sentence`` だけです。
public protocol Saturation: Sendable {}

/// 1つの文として言い切れる節。`render()` で英文にできます。
public protocol Sentence: Saturation {}

/// 平叙文。疑問文にしたり、and や but でほかの文につないだりできます。
///
/// - 正: `She is busy, but he can come.`
/// - 誤: `Is she busy, but he can come.`
public protocol Statement: Sentence {}

/// すべてそろった節。
///
/// - 正: `He left the phone.`
public enum Complete: Statement {}

/// 疑問文になった節。もう出来上がっているので、あとから場所を空けたり、もう一度疑問文にしたりはできません。
///
/// - 正: `Does she talk about the movie?`
/// - 誤: `What does she talk about?` を、Yes / No の疑問文から作る
public enum Question: Sentence {}

/// 主語のない節。それだけでは文になりません。動名詞や不定詞になって、ほかの文の部品になります。
///
/// 時制も助動詞も付きません。主語を書かずに `init` を呼ぶと、この節になります。
///
/// - 正: `Buying gifts is stressful.` ← `Gerund(Buy(object: Gift().plural()))`
/// - 誤: `Buying gifts.` → 主語と時制のある動詞がない
public enum Subjectless: Saturation {}

/// 主語のない節を、完了形にしたもの: having seen, to have seen
///
/// 動名詞と to 不定詞にはなれますが、知覚動詞や使役動詞の補語にはなれません。
///
/// - 正: `Having seen her is great.`
/// - 誤: `She watched him have opened it.`
public enum SubjectlessPerfect: Saturation {}

/// 主語のある節。
public protocol HasSubject: Saturation {}

extension Complete: HasSubject {}
extension Question: HasSubject {}
extension MissingSubject: HasSubject {}
extension MissingObject: HasSubject {}
extension MissingComplement: HasSubject {}

/// 1か所が空いた節。関係代名詞や疑問詞が、空いた場所の代わりをします。
///
/// - 正: the phone that `he left ▢`
/// - 誤: the phone that `he left it` → 空いた場所がない
public protocol Incomplete: Saturation {
  /// 空いた場所に入るはずのもの。関係代名詞の節では、説明されている名詞句（先行詞）です。
  associatedtype Missing: Antecedent
}

/// 主語が空いた節: the man who `▢ left`
public enum MissingSubject<Missing: Antecedent>: Incomplete {}

/// 動詞か前置詞の目的語が空いた節: the phone that `he left ▢`
public enum MissingObject<Missing: Antecedent>: Incomplete {}

/// 補語が空いた節: what `it is ▢`
public enum MissingComplement<Missing: Antecedent>: Incomplete {}
