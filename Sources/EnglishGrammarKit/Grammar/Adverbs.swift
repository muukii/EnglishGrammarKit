// 副詞。単語は1語が1つの型で、準拠している protocol で置ける場所が決まります。
//
//     struct Loudly: MannerAdverb { static let text = "loudly" }

/// 副詞。動詞を説明します。いつも副詞の働きをします。
///
/// - 正: `She worked quietly.`
/// - 誤: `She worked quiet.`
public protocol Adverb: Word, Adverbial {
  static var text: String { get }
  /// Attaches the adverb with a degree word: "as quickly as he can".
  static func _attach(_ degree: _ResolvedDegree, to clause: inout _ResolvedClause)
}

extension Adverb {
  // With a degree word, adverbs go to the end, where there is room for a long comparison.
  public static func _attach(_ degree: _ResolvedDegree, to clause: inout _ResolvedClause) {
    clause.adjuncts.append(.atEnd(ResolvedAdverb(text, degree), .manner))
  }
}

/// An adverb that `.adverb { … }` puts where its kind belongs.
public protocol _PlacedAdverb: Adverb {}

/// 様子を表す副詞。動詞の前にも、文の終わりにも置けます: quickly, carefully
///
/// - 正: `She quickly picked up the phone.` / `She picked up the phone quickly.`
/// - 誤: `She picked up quickly the phone.` → 動詞と目的語の間には入らない
public protocol MannerAdverb: Adverb {}

extension MannerAdverb {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.mannerBeforeVerb(Self.text))
  }
}

/// 文の終わりに置いた、様子を表す副詞: She picked up the phone **quickly**.
public struct AtEnd<A: MannerAdverb>: Adverbial {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.atEnd(ResolvedAdverb(A.text), .manner))
  }
}

/// 動詞と目的語の後ろにだけ置ける、様子を表す副詞: hard, well
///
/// - 正: `She worked hard.`
/// - 誤: `She hard worked.`
public protocol FinalMannerAdverb: _PlacedAdverb {}

extension FinalMannerAdverb {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.mannerAfterObject(ResolvedAdverb(Self.text)))
  }

  public static func _attach(_ degree: _ResolvedDegree, to clause: inout _ResolvedClause) {
    // "She worked very hard at school", but "She worked at school as hard as she could"
    let adverb = ResolvedAdverb(text, degree)
    clause.adjuncts.append(degree.comparison.isEmpty ? .mannerAfterObject(adverb) : .atEnd(adverb, .manner))
  }
}

/// 頻度を表す副詞。一般動詞の前、be や助動詞の後ろに入ります: always, often
///
/// - 正: `She always goes.` / `She is always busy.`
/// - 誤: `She goes always.` / `She always is busy.`
public protocol FrequencyAdverb: _PlacedAdverb {}

extension FrequencyAdverb {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.frequency(Self.text))
  }

  public static func _attach(_ degree: _ResolvedDegree, to clause: inout _ResolvedClause) {
    clause.adjuncts.append(.atEnd(ResolvedAdverb(text, degree), .frequency))
  }
}

/// いつかを表す副詞。文の終わりに入ります: soon
///
/// 様子ではなく時を表すので、``MannerAdverb`` ではありません。yesterday などと違って、時制は決まりません。
///
/// - 正: `She will reply soon.`
/// - 誤: `She will reply soon the letter.`
public protocol TimeAdverb: _PlacedAdverb {}

extension TimeAdverb {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.time(ResolvedAdverb(Self.text)))
  }

  public static func _attach(_ degree: _ResolvedDegree, to clause: inout _ResolvedClause) {
    clause.adjuncts.append(.time(ResolvedAdverb(text, degree)))
  }
}

/// 「〜も」のように、文のどこかに焦点を当てる副詞: also
///
/// 頻度の副詞と同じく、一般動詞の前、be や助動詞の後ろに入ります。
///
/// - 正: `She also likes music.` / `It can also be great.`
/// - 誤: `She likes also music.`
public protocol FocusAdverb: _PlacedAdverb {}

extension FocusAdverb {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.focus(Self.text))
  }
}

/// What ``PlaceAdverb`` and ``DirectionAdverb`` share.
public protocol _LocationAdverb: Adverb {}

extension _LocationAdverb {
  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.place(Self.text))
  }
}

/// 場所を表す副詞。前置詞は要りません: here, there
///
/// - 正: `She worked here.`
/// - 誤: `She worked at here.`
public protocol PlaceAdverb: _LocationAdverb, _PlacedAdverb {}

/// 行き先を表す副詞。移動や到着の動詞に付き、to は要りません: home
///
/// - 正: `She went home.` / `She arrived home.`
/// - 誤: `She went to home.` / `She studied home.`
public protocol DirectionAdverb: _LocationAdverb {}

/// 様子を表す副詞を、動詞の前に置くことを表します。書かなければ、こちらになります。
public enum BeforeVerb: Sendable { case beforeVerb }

/// 様子を表す副詞を、文の終わりに置くことを表します。
public enum SentenceEnd: Sendable { case end }

extension VerbHeaded {
  /// 様子を表す副詞を、動詞の前に置きます。
  public func manner<A: MannerAdverb>(_ adverb: A) -> Modified<A> { modified(adverb) }

  public func manner<A: MannerAdverb>(_ adverb: A, at _: BeforeVerb) -> Modified<A> {
    modified(adverb)
  }

  /// 様子を表す副詞を、文の終わりに置きます。
  public func manner<A: MannerAdverb>(_ adverb: A, at _: SentenceEnd) -> Modified<AtEnd<A>> {
    modified(AtEnd())
  }

  /// hard や well を付けます。動詞と目的語の後ろに入ります。
  public func manner<A: FinalMannerAdverb>(_ adverb: A) -> Modified<A> { modified(adverb) }

  /// 頻度を表す副詞を付けます。
  public func frequency<A: FrequencyAdverb>(_ adverb: A) -> Modified<A> { modified(adverb) }

  /// 焦点を当てる副詞を付けます: also
  public func focus<A: FocusAdverb>(_ adverb: A) -> Modified<A> { modified(adverb) }

  /// 場所を表す副詞を付けます。
  public func place<A: PlaceAdverb>(_ adverb: A) -> Modified<A> { modified(adverb) }
}

extension VerbHeaded where Head: TakesDirectionAdverb {
  /// 行き先を表す副詞を付けます: went home
  public func place<A: DirectionAdverb>(_ adverb: A) -> Modified<A> { modified(adverb) }
}

// The same on a verb phrase, where the type can stay short.
extension _VerbPhraseCore {
  public func manner<A: MannerAdverb>(_ adverb: A) -> ModifiedVerb<Self, A> { modified(adverb) }

  public func manner<A: MannerAdverb>(_ adverb: A, at _: BeforeVerb) -> ModifiedVerb<Self, A> {
    modified(adverb)
  }

  public func manner<A: MannerAdverb>(_ adverb: A, at _: SentenceEnd) -> ModifiedVerb<Self, AtEnd<A>> {
    modified(AtEnd())
  }

  public func manner<A: FinalMannerAdverb>(_ adverb: A) -> ModifiedVerb<Self, A> { modified(adverb) }

  public func frequency<A: FrequencyAdverb>(_ adverb: A) -> ModifiedVerb<Self, A> { modified(adverb) }

  public func focus<A: FocusAdverb>(_ adverb: A) -> ModifiedVerb<Self, A> { modified(adverb) }

  public func place<A: PlaceAdverb>(_ adverb: A) -> ModifiedVerb<Self, A> { modified(adverb) }
}

extension _VerbPhraseCore where Head: TakesDirectionAdverb {
  public func place<A: DirectionAdverb>(_ adverb: A) -> ModifiedVerb<Self, A> { modified(adverb) }
}
