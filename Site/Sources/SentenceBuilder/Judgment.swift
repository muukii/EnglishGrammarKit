import EnglishGrammarKit

// 組み合わせが文法に合うかを、ライブラリの型に尋ねる所。
//
// 規則はここに書きません。「この型は、このprotocolに準拠しているか」を実行時に尋ね、合わなければ、
// ライブラリがその組み合わせに付けているコンパイルエラーの文をそのまま返します。
// 尋ねたあとの組み立ては、ふつうのジェネリックな関数です。だから、規則に合わない組み立ては、
// このサイトのコードとしてもコンパイルできません。

/// コンパイルできない理由。
public struct Rejection: Error, Hashable, Sendable {
  /// ライブラリの、コンパイルエラーの文。ライブラリが文を用意していない組み合わせでは `nil`。
  public let message: String?
  /// どの型が、どのprotocolに準拠していないか: `Uncountable`, `SingularCountForm`
  public let type: String
  public let rule: String
  /// 直す場所。
  public let slot: Slot
}

/// `type` が `rule` に準拠しているかを確かめ、準拠していれば `cast` を返します。
///
/// 実行時の `as?` は、`@available(*, unavailable)` の付いた準拠も通します。ライブラリはその準拠を
/// 「使えない書き方」の説明に使っているので、表（libraryMessages）にあるものは、準拠していないと見なします。
func require<T>(
  _ type: Any.Type, _ rule: String, _ cast: T?, at slot: Slot, otherwise explanation: String? = nil
) throws(Rejection) -> T {
  let name = String(describing: type)
  let message = libraryMessages["\(name): \(rule)"]
  if message == nil, let cast { return cast }
  throw Rejection(message: message ?? explanation, type: name, rule: rule, slot: slot)
}

/// protocolではなく、関数に付いている説明。鍵は、囲んでいる型と宣言です。
enum Explanation {
  static let bareSingular = member("_BareSingular / public func that<C: VerbHeaded>(_ clause: (Gap<Self>)")
  static let part = member("_PartsBuilder / public static func buildBlock<V: Verb, X>(_ part: X)")
  static let question = member("_PartsBuilder / public static func buildBlock<V: Verb, C: Clause>(_ part: C)")
  static let bareInfinitive = member("_PartsBuilder / public static func buildBlock<V: Verb, C: VerbPhrase>(_ part: C)")
  static let toInfinitive = member("_PartsBuilder / public static func buildBlock<V: Verb, C: VerbPhrase>(_ part: ToInfinitive<C>)")
  static let nounAndVerb = member("_PartsBuilder / public static func buildBlock<V: Verb, O: _Argument, C: VerbPhrase>(_ first: O, _ second: C)")
  static let noParts = member("Verb / public func callAsFunction()")
  static let twoNouns = member("_PartsBuilder / public static func buildBlock<V: Verb, O: _Argument, X: NounPhrase>(_ first: O, _ second: X)")
  static let ambiguousNouns = member(
    "_PartsBuilder / public static func buildBlock<V: DitransitiveVerb & ComplexTransitiveVerb, O: NounPhrase, C: NounPhrase>(_ first: O, _ second: C)")
  static let nounAndAdjective = member("_PartsBuilder / public static func buildBlock<V: Verb, O: _Argument, C: AdjectivePhrase>(_ first: O, _ second: C)")
  static let twoParts = member("_PartsBuilder / public static func buildBlock<V: Verb, X, Y>(_ first: X, _ second: Y)")
  static let modalAfterTense = member("VerbHeaded where Finiteness: DecidedFiniteness / public func modal<M: Modal>(_ modal: M)")
  static let elliptical = member("VerbHeaded where Saturation: Elliptical / public func render()")

  static let all = [
    bareSingular, part, question, bareInfinitive, toInfinitive, nounAndVerb, noParts, twoNouns, ambiguousNouns, nounAndAdjective, twoParts, modalAfterTense,
    elliptical,
  ]

  /// ライブラリの宣言が変わったら、`site-tool check` が見つけます。
  private static func member(_ key: String) -> String { libraryMessages[key] ?? "?? \(key)" }
}

// MARK: - 条件を満たすときだけできること
//
// 「N.Form が SingularCountForm なら、a を付けられる」のような、関連型への条件を実行時に尋ねるための型です。
// 条件付きの準拠にしておくと、`as?` が条件を確かめます。

enum Noun_<N: NounHeaded> {}

protocol TakesPlural { static func apply(_ noun: Any) -> any NounHeaded }
extension Noun_: TakesPlural where N.Form: PluralizableForm {
  static func apply(_ noun: Any) -> any NounHeaded { (noun as! N).plural() }
}

protocol TakesAnyAdjective { static func apply(_ noun: Any, _ adjective: any AttributiveAdjective) -> any NounHeaded }
extension Noun_: TakesAnyAdjective where N.Form: TakesAdjective {
  static func apply(_ noun: Any, _ adjective: any AttributiveAdjective) -> any NounHeaded {
    func attach(_ adjective: some AttributiveAdjective) -> any NounHeaded { (noun as! N).adjective(adjective) }
    return attach(adjective)
  }
}

protocol TakesOn { static func apply(_ noun: Any) -> any NounHeaded }
extension Noun_: TakesOn where N.Form: TakesPrepositionalPhrase {
  static func apply(_ noun: Any) -> any NounHeaded { (noun as! N).on { The { Table() } } }
}

protocol TakesGeneralDeterminer { static func apply(_ noun: Any, _ determiner: any _GeneralDeterminer) -> any NounHeaded }
extension Noun_: TakesGeneralDeterminer where N.Form: UndeterminedForm {
  static func apply(_ noun: Any, _ determiner: any _GeneralDeterminer) -> any NounHeaded {
    func attach(_ determiner: some _GeneralDeterminer) -> any NounHeaded { determiner { noun as! N } }
    return attach(determiner)
  }
}

protocol TakesSingularDeterminer { static func apply(_ noun: Any, _ determiner: any _SingularDeterminer) -> any NounHeaded }
extension Noun_: TakesSingularDeterminer where N.Form: SingularCountForm {
  static func apply(_ noun: Any, _ determiner: any _SingularDeterminer) -> any NounHeaded {
    func attach(_ determiner: some _SingularDeterminer) -> any NounHeaded { determiner { noun as! N } }
    return attach(determiner)
  }
}

protocol TakesMany { static func apply(_ noun: Any) -> any NounHeaded }
extension Noun_: TakesMany where N.Form: PluralCountForm {
  static func apply(_ noun: Any) -> any NounHeaded { Many() { noun as! N } }
}

protocol TakesMuch { static func apply(_ noun: Any) -> any NounHeaded }
extension Noun_: TakesMuch where N.Form: MassForm {
  static func apply(_ noun: Any) -> any NounHeaded { Much() { noun as! N } }
}

protocol TakesThisWord { static func apply(_ noun: Any) -> any NounHeaded }
extension Noun_: TakesThisWord where N.Form: UndeterminedForm, N.Number: TakesThis {
  static func apply(_ noun: Any) -> any NounHeaded { This() { noun as! N } }
}

protocol TakesTheseWord { static func apply(_ noun: Any) -> any NounHeaded }
extension Noun_: TakesTheseWord where N.Form: UndeterminedForm, N.Number: TakesThese {
  static func apply(_ noun: Any) -> any NounHeaded { These() { noun as! N } }
}

protocol TakesRelativeClause { static func apply(_ noun: Any, omitted: Bool) -> any NounHeaded }
extension Noun_: TakesRelativeClause where N: NounPhrase, N.Form: DescribableForm {
  static func apply(_ noun: Any, omitted: Bool) -> any NounHeaded {
    let noun = noun as! N
    return omitted
      ? noun.that(.omitted) { gap in He { Leave { gap } }.tense(.past) }
      : noun.that { gap in He { Leave { gap } }.tense(.past) }
  }
}

/// 主語を待っている、ほかは全部そろった動詞句。
protocol ReadyPredicate: _VerbPhraseCore where Saturation.WithSubject == Complete {}
extension VerbFrame: ReadyPredicate where Saturation.WithSubject == Complete {}

enum TwoObjects<V: DitransitiveVerb, O: NounPhrase> {}
protocol TakesPersonAndNoun { static func apply(_ verb: Any, _ object: Any) -> any ReadyPredicate }
extension TwoObjects: TakesPersonAndNoun where V._TakesNounComplement == _No, O.Form: DirectObjectForm {
  static func apply(_ verb: Any, _ object: Any) -> any ReadyPredicate {
    (verb as! V) {
      He()
      object as! O
    }
  }
}

enum Joining<S: NounPhrase, P: ReadyPredicate> {}

protocol JoinsSubjectWithDo { static func apply(_ subject: Any, _ predicate: Any) -> any PlainClause }
extension Joining: JoinsSubjectWithDo where S: SubjectWithDo, P._SubjectDemand == _DoneAction {
  static func apply(_ subject: Any, _ predicate: Any) -> any PlainClause { (subject as! S).predicate { predicate as! P } }
}

protocol JoinsOnePerson { static func apply(_ subject: Any, _ predicate: Any) -> any PlainClause }
extension Joining: JoinsOnePerson where S.Referent == Person, S.Number == Singular, P._SubjectDemand: _FitsOnePerson {
  static func apply(_ subject: Any, _ predicate: Any) -> any PlainClause { (subject as! S).predicate { predicate as! P } }
}

protocol JoinsManyPeople { static func apply(_ subject: Any, _ predicate: Any) -> any PlainClause }
extension Joining: JoinsManyPeople where S.Referent == Person, S.Number == Plural, P._SubjectDemand: _FitsManyPeople {
  static func apply(_ subject: Any, _ predicate: Any) -> any PlainClause { (subject as! S).predicate { predicate as! P } }
}

protocol JoinsThing { static func apply(_ subject: Any, _ predicate: Any) -> any PlainClause }
extension Joining: JoinsThing where S.Referent == Thing, P._SubjectDemand: _FitsThing {
  static func apply(_ subject: Any, _ predicate: Any) -> any PlainClause { (subject as! S).predicate { predicate as! P } }
}

enum Moving<C: PlainClause> {}
protocol TakesDirection { static func apply(_ clause: Any, _ adverb: any DirectionAdverb) -> any PlainClause }
extension Moving: TakesDirection where C.Head: TakesDirectionAdverb {
  static func apply(_ clause: Any, _ adverb: any DirectionAdverb) -> any PlainClause {
    func attach(_ adverb: some DirectionAdverb) -> any PlainClause { (clause as! C).place(adverb) }
    return attach(adverb)
  }
}
