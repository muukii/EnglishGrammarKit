// 動詞を中心にしたまとまり。主語があれば節、なければ動詞句です。
//
//     Buy(object: Gift().a())                              動詞句（VerbPhrase）
//     She().predicate(Buy(object: Gift().a()))             節（Clause）、文にもなる
//     She().predicate(Buy(object: Gift().a())).tense(.past)
//
// 書く順は自由ですが、typeは1つに決まります。主語と述語、時制、否定、完了形には、typeの中に決まった場所があります。

/// 動詞を中心にしたまとまり。主語があれば節（``Clause``）、なければ動詞句（``VerbPhrase``）です。
///
/// 次の性質を、すべて型で持っています。
///
/// - `Head`: 中心の動詞。付けられる前置詞などを決めます（``Verb``）。
/// - `Saturation`: 必要なものがそろっているか（``EnglishGrammarKit/Saturation``）。
/// - `Finiteness`: 時制か助動詞（``EnglishGrammarKit/Finiteness``）。
/// - `Polarity`: 肯定か否定か（``EnglishGrammarKit/Polarity``）。
/// - `Aspect`: 完了形か（``EnglishGrammarKit/Aspect``）。
/// - `Subject` と `Predicate`: 主語と、述語の動詞句。
///
/// ないと壊れるもの（主語、目的語、補語）は引数に渡します。
/// 外しても成り立つもの（副詞の働きをするもの）は modifier で付けます。
///
/// 用語: このパッケージの名前です。句の中心の語を head（主要部）と呼ぶことからとりました。
///
/// 出典: [Head (linguistics), Wikipedia](https://en.wikipedia.org/wiki/Head_(linguistics))
public protocol VerbHeaded<Head, Saturation>: Constituent, _SentencePart {
  associatedtype Head: Verb
  associatedtype Saturation: EnglishGrammarKit.Saturation
  associatedtype Finiteness: EnglishGrammarKit.Finiteness
  associatedtype Polarity: EnglishGrammarKit.Polarity
  associatedtype Aspect: EnglishGrammarKit.Aspect
  associatedtype Subject: SubjectPosition
  associatedtype Predicate: _VerbPhraseCore where Predicate.Head == Head
  associatedtype Body: VerbHeaded
  where
    Body.Head == Head, Body.Saturation == Saturation, Body.Finiteness == Finiteness,
    Body.Polarity == Polarity, Body.Aspect == Aspect, Body.Subject == Subject, Body.Predicate == Predicate

  var body: Body { get }

  /// Implemented by the building blocks of this library. Types that provide `body` don't need it.
  var _structure: SubjectPredicate<Finiteness, Subject, Predicate, Polarity, Aspect, Saturation> { get }
  func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause
}

extension VerbHeaded {
  public var _structure: SubjectPredicate<Finiteness, Subject, Predicate, Polarity, Aspect, Saturation> {
    body._structure
  }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    _structure._resolve(in: environment)
  }

  public func _resolveParts(in environment: _GrammarEnvironment) -> _ResolvedParts {
    _ResolvedParts(first: _resolve(in: environment))
  }
}

// MARK: - 節

/// 節。主語と動詞があるまとまりです。
///
/// - 独立節: それだけで文になれます（``Independent``）。He left the phone.
/// - 従属節: ほかの文の部品になります。いま書けるのは、名詞にかかる ``RelativeClause`` です。that he left
///
/// 節の `Saturation` を見ると、独立できるか、どこかが空いているかが分かります。
///
/// SwiftUIの `View` のように、`body` でほかの節を返して、自分の部品を作れます。
/// 時制や否定をまだ付けていない節なら、``PlainClause`` を返します。
///
/// ```swift
/// struct MorningRoutine: Clause, Sentence {
///   var body: some PlainClause<EatVerb> { She().predicate(Eat()).frequency(.always) }
/// }
/// ```
///
/// 用語: clause（節）。文法の用語です。
///
/// 出典: [Clause, Wikipedia](https://en.wikipedia.org/wiki/Clause)、[The Grammatical Hierarchy: Words, Phrases, Clauses, and Sentences, UCL Internet Grammar of English](https://www.ucl.ac.uk/internet-grammar/clauses/xclau7.htm)
public protocol Clause<Head, Saturation>: VerbHeaded where Saturation: HasSubject {}

/// まだ何も付けていない節。時制も助動詞も、否定も完了形もない平叙文です。
///
/// これから、時制も否定も完了形も、1回ずつ付けられます。`body` の型に使うと、`some` で中身が隠れても、
/// そのことが伝わります。
///
/// ```swift
/// struct MorningRoutine: Clause, Sentence {
///   var body: some PlainClause<EatVerb> { She().predicate(Eat()) }
/// }
///
/// MorningRoutine().negative().tense(.past)  // She did not eat.
/// ```
///
/// 用語: このパッケージの名前です。文法では、ただの節です。
///
/// 出典: [Clause, Wikipedia](https://en.wikipedia.org/wiki/Clause)
public protocol PlainClause<Head>: Clause
where Saturation == Complete, Finiteness == UnstatedTense, Polarity == Affirmative, Aspect == SimpleAspect {}

/// 主語と述語の組。節の骨組みです。
///
/// どの順に書いても、同じ文なら同じ型になります。
///
/// ```swift
/// She().predicate(Leave()).negative().tense(.past)
/// She().predicate(Leave()).tense(.past).negative()
/// Leave(subject: .she).tense(.past).negative()
/// // SubjectPredicate<Past<NoTime>, She, VerbFrame<LeaveVerb, SV, Subjectless>, Negative<Not>, SimpleAspect, Complete>
/// ```
///
/// 並びは、外側のものから順です。
///
/// 1. `Finiteness`: 時制か助動詞。節全体にかかるので、先頭です。疑問文なら ``Question`` に入ります。
/// 2. `Subject`: 主語
/// 3. `Predicate`: 述語。動詞と、目的語や補語、副詞の働きをするもの
/// 4. `Polarity`: 肯定か否定か
/// 5. `Aspect`: 完了形か
/// 6. `Saturation`: 必要なものがそろっているか
///
/// 否定や完了形が付いた動詞句（not to go / having gone）も、主語を言わない（``Unspoken``）だけで、同じ形です。
///
/// 用語: このパッケージの名前です。節を主語（subject）と述語（predicate）に分ける見方をもとにしています。
///
/// 出典: [Predicate (grammar), Wikipedia](https://en.wikipedia.org/wiki/Predicate_(grammar))
public struct SubjectPredicate<
  Finiteness: EnglishGrammarKit.Finiteness,
  Subject: SubjectPosition,
  Predicate: _VerbPhraseCore,
  Polarity: EnglishGrammarKit.Polarity,
  Aspect: EnglishGrammarKit.Aspect,
  Saturation: EnglishGrammarKit.Saturation
>: VerbHeaded {
  public typealias Head = Predicate.Head

  let finiteness: Finiteness
  let subject: Subject
  let predicate: Predicate

  public var body: Self { self }
  public var _structure: Self { self }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var environment = environment
    finiteness._decide(&environment)
    Polarity._decide(&environment)
    Aspect._decide(&environment)
    var clause = predicate._resolve(in: environment)
    clause.arguments.subject = subject._resolveArgument(.subjective, in: environment)
    finiteness._finish(&clause, in: environment)
    return clause
  }
}

extension SubjectPredicate: Clause where Saturation: HasSubject {}
extension SubjectPredicate: Sentence where Saturation: Independent {}
extension SubjectPredicate: VerbPhrase, Phrase where Saturation: LacksSubject {}
extension SubjectPredicate: PlainClause
where Saturation == Complete, Finiteness == UnstatedTense, Polarity == Affirmative, Aspect == SimpleAspect {}

/// 動詞に主語まで渡した、まだ何も付いていない節。
///
/// 用語: このパッケージの名前です。文法では、ただの節です。
///
/// 出典: [Clause, Wikipedia](https://en.wikipedia.org/wiki/Clause)
public typealias VerbClause<
  Subject: SubjectPosition, Head: Verb, Pattern: SentencePattern, PhraseState: LacksSubject, State: Saturation
> = SubjectPredicate<UnstatedTense, Subject, VerbFrame<Head, Pattern, PhraseState>, Affirmative, SimpleAspect, State>

// MARK: - 動詞句

/// 動詞句。動詞と、その目的語や補語、修飾語のまとまりです。主語はありません。
///
/// 主語に続けると、述語になります。動名詞や不定詞（``VerbalPhrase``）にすると、ほかの文の部品になります。
///
/// - 正: `She().predicate(Buy(object: Gift().a()))` → She buys a gift.
/// - 正: `Gerund(Buy(object: Gift().plural()))` → buying gifts
/// - 誤: `Buy(object: Gift().plural()).render()` → 主語がない
///
/// 用語: verb phrase（動詞句）。文法の用語です。
///
/// 出典: [Verb phrase, Wikipedia](https://en.wikipedia.org/wiki/Verb_phrase)
public protocol VerbPhrase<Head, Saturation>: Phrase, VerbHeaded where Saturation: LacksSubject {}

/// A verb phrase without tense, negation or "have": what stays the same wherever the phrase is used.
public protocol _VerbPhraseCore: VerbPhrase
where Finiteness == Nonfinite, Polarity == Affirmative, Aspect == SimpleAspect, Subject == Unspoken, Predicate == Self, Body == Self {
  /// What this phrase asks of its subject.
  associatedtype _SubjectDemand: Sendable
}

extension _VerbPhraseCore {
  public var body: Self { self }
  public var _structure: SubjectPredicate<Nonfinite, Unspoken, Self, Affirmative, SimpleAspect, Saturation> {
    SubjectPredicate(finiteness: Nonfinite(), subject: Unspoken(), predicate: self)
  }
}

// MARK: - 動詞にかかるもの

/// 副詞の働きをするものが付いた動詞句: **quickly** leave
///
/// 文に付けても、中の動詞句に付きます。
///
/// ```swift
/// She().predicate(Leave().manner(.quickly))
/// She().predicate(Leave()).manner(.quickly)
/// // どちらも述語は ModifiedVerb<VerbFrame<LeaveVerb, SV, Subjectless>, Quickly>
/// ```
///
/// いくつも付けたときは、書いた順に外側へ重なります。
///
/// 用語: このパッケージの名前です。修飾語（modifier）の付いた動詞句です。
///
/// 出典: [Grammatical modifier, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_modifier)
public struct ModifiedVerb<Content: _VerbPhraseCore, Modifier: Adverbial>: _VerbPhraseCore {
  public typealias Head = Content.Head
  public typealias Saturation = Content.Saturation
  public typealias _SubjectDemand = Content._SubjectDemand

  let content: Content
  let modifier: Modifier

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var clause = content._resolve(in: environment)
    modifier._attach(to: &clause, in: environment)
    return clause
  }
}

extension _VerbPhraseCore {
  func modified<M: Adverbial>(_ modifier: M) -> ModifiedVerb<Self, M> {
    ModifiedVerb(content: self, modifier: modifier)
  }
}

extension VerbHeaded {
  /// 述語に、副詞の働きをするものが付いた形。
  public typealias Modified<M: Adverbial> =
    SubjectPredicate<Finiteness, Subject, ModifiedVerb<Predicate, M>, Polarity, Aspect, Saturation>

  func modified<M: Adverbial>(_ modifier: M) -> Modified<M> {
    let structure = _structure
    return SubjectPredicate(
      finiteness: structure.finiteness, subject: structure.subject,
      predicate: structure.predicate.modified(modifier))
  }
}
