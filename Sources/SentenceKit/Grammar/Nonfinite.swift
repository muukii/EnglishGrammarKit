// 主語のない節の使い方。
//
// 動詞は、主語を言わずに、ほかの文の部品になれます。形は使う場所で決まります。
//
//     Buy(object: gift.plural())            // まだ形が決まっていない
//     Gerund(Buy(object: gift.plural()))    // 動名詞      buying gifts
//     .purpose(Buy(object: gift.plural()))  // to 不定詞   to buy gifts
//     Watch(object: he, complement: Buy(object: gift.plural()))  // 原形不定詞  watch him buy gifts
//
// 学校文法では、まとめて準動詞と呼びます。

/// 準動詞にできる節。主語も時制もない節だけです。
///
/// - 正: `to open a gift` / `opening a gift`
/// - 誤: `to he opens a gift`
public protocol Nonfinite: Saturation {}

extension Subjectless: Nonfinite {}

@available(*, unavailable, message: "to 不定詞や動名詞、原形不定詞にする動詞に、主語は書きません。subject: を外します")
extension Complete: Nonfinite {}

// MARK: - 動名詞

/// 動名詞。動詞を「〜すること」という名詞にします。
///
/// 中は動詞なので目的語や副詞を取れます。外から見ると名詞句で、いつも単数です。
///
/// - 正: `Buying gifts is stressful.`
/// - 誤: `Buying gifts are stressful.` / `The buying gifts is stressful.`
public struct Gerund<Content: Clause>: NounPhrase where Content.Saturation: Nonfinite {
  public typealias Form = GerundForm
  public typealias Number = Singular
  public typealias Referent = Thing

  let content: Content

  public init(_ content: Content) { self.content = content }

  public var body: Self { self }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(
      head: .gerund(content._resolve(in: environment.innerClause())), agreement: .thirdSingular)
  }
}

// MARK: - to 不定詞

extension Clause {
  /// 目的を to 不定詞で足します（副詞的用法）。「〜するために」です。
  ///
  /// 付けた動詞にかかります。文の終わりに入ります。
  ///
  /// - 正: `She went home to sleep.`
  /// - 誤: `She went home to slept.`
  public func purpose<C: Clause>(_ clause: C) -> some Clause<Head, Saturation>
  where C.Saturation: Nonfinite {
    AdjunctClause<Self, Saturation>(content: self) { environment in
      .purpose(clause._resolve(in: environment.innerClause()))
    }
  }
}

/// 形式主語。本当の主語が長いとき、文の頭に置く it です。
///
/// 「それ」という意味はありません。代名詞の `it` とは別のものなので、`.it` と書きます。
///
/// - 正: `It is great to watch movies.` ← `Be(subject: .it, complement: .great, to: Watch(…))`
/// - 誤: `This is great to watch movies.`
public enum FormalSubject: Sendable { case it }

extension VerbClause where Head: TakesFormalSubject {
  /// It is great to watch movies. to の後ろが本当の主語です。
  public init<P: DescribesAction, C: Clause>(
    subject: FormalSubject, complement: Adjective<P>, to realSubject: C
  )
  where C.Saturation: Nonfinite, Saturation == Complete {
    self.init(
      subject: .formalSubject, complement: .adjective(complement.lexeme), realSubject: realSubject)
  }

  @available(*, unavailable, message: "「〜することは…だ」の主語は、形式主語の .it です: It is great to …")
  public init<S: NounPhrase, P: AdjectivePosition, C: Clause>(
    subject: S, complement: Adjective<P>, to realSubject: C
  )
  where Saturation == Complete { fatalError() }
}
