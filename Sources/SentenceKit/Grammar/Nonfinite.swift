// 主語のない節の使い方。
//
// 動詞は、主語を言わずに、ほかの文の部品になれます。形は使う場所で決まります。
//
//     let gifts = Gift().plural()
//
//     Buy(object: gifts)            // まだ形が決まっていない
//     Gerund(Buy(object: gifts))    // 動名詞      buying gifts
//     .purpose(Buy(object: gifts))  // to 不定詞   to buy gifts
//     Watch(object: He(), complement: Buy(object: gifts))  // 原形不定詞  watch him buy gifts
//
// 型でも、Gerund<…> / ToInfinitive<…> / BareInfinitive<…> と見分けられます。学校文法では、まとめて準動詞と呼びます。

/// 準動詞にできる節。主語も時制もない節だけです。
///
/// - 正: `to open a gift` / `opening a gift`
/// - 誤: `to he opens a gift`
public protocol Nonfinite: Saturation {}

extension Subjectless: Nonfinite {}
extension SubjectlessPerfect: Nonfinite {}

@available(*, unavailable, message: "to 不定詞や動名詞、原形不定詞にする動詞に、主語は書きません。subject: を外します")
extension Complete: Nonfinite {}

/// 知覚動詞や使役動詞の補語になれる節。原形だけで、完了形にはできません。
///
/// - 正: `She watched him open it.`
/// - 誤: `She watched him have opened it.`
public protocol PlainForm: Nonfinite {}

extension Subjectless: PlainForm {}

@available(*, unavailable, message: "知覚動詞や使役動詞の補語は、完了形にしません: watch him open it")
extension SubjectlessPerfect: PlainForm {}

@available(*, unavailable, message: "to 不定詞や動名詞、原形不定詞にする動詞に、主語は書きません。subject: を外します")
extension Complete: PlainForm {}

// MARK: - 動名詞

/// 動名詞。動詞を「〜すること」という名詞にします。
///
/// 中は動詞なので目的語や副詞を取れます。外から見ると名詞句で、いつも単数です。
///
/// - 正: `Buying gifts is stressful.`
/// - 誤: `Buying gifts are stressful.` / `The buying gifts is stressful.`
public struct Gerund<Content: Clause>: _PrimitiveNounPhrase, ThingNoun where Content.Saturation: Nonfinite {
  public typealias Form = GerundForm
  public typealias Number = Singular

  let content: Content

  public init(_ content: Content) { self.content = content }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(
      head: .gerund(content._resolve(in: environment.innerClause())), agreement: .thirdSingular)
  }
}

// MARK: - to 不定詞

/// to 不定詞: **to watch** movies
///
/// 節にかかると、目的を表します（副詞的用法）。形式主語の it と使うと、本当の主語になります（名詞的用法）。
///
/// - 正: `She went home to sleep.` / `It is great to watch movies.`
/// - 誤: `She went home to slept.` → to の後ろは原形
public struct ToInfinitive<Content: Clause>: ClauseModifier {
  let content: Content

  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.purpose(content._resolve(in: environment.innerClause())))
  }
}

extension Clause {
  /// 目的を to 不定詞で足します（副詞的用法）。「〜するために」です。
  ///
  /// 付けた動詞にかかります。文の終わりに入ります。
  ///
  /// - 正: `She went home to sleep.` ← `.purpose(Sleep())`
  public func purpose<C: Clause>(_ clause: C) -> ModifiedClause<Self, ToInfinitive<C>>
  where C.Saturation: Nonfinite { modified(ToInfinitive(content: clause)) }
}

extension VerbClause where Head: TakesFormalSubject {
  /// It is great to watch movies. to の後ろが本当の主語です。
  public init<A: DescribesAction, C: Clause>(subject: FormalIt, complement: A, to realSubject: C)
  where C.Saturation: Nonfinite, Pattern == FormalSVC<A, C>, Saturation == Complete {
    self.init(FormalSVC(complement: complement, realSubject: ToInfinitive(content: realSubject)))
  }

  @available(*, unavailable, message: "「〜することは…だ」の主語は、形式主語の FormalIt() です: It is great to …")
  public init<S: NounPhrase, A: Adjective, C: Clause>(subject: S, complement: A, to realSubject: C)
  where Pattern == FormalSVC<A, C>, Saturation == Complete { fatalError() }
}
