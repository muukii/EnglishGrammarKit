// 限定詞。a / the / my / this / every / many など、名詞の一番前に付く語です。
//
// 学校文法では、冠詞（a / the）、所有格（my）、指示形容詞（this）などに分かれます。
// どれも同じ場所を取り合うので、ここではまとめて限定詞として扱います。

/// 限定詞を付けられる形。1つの名詞に付くのは1つだけです。
///
/// - 正: `the phone` / `my phone`
/// - 誤: `the my phone` / `the she` / `the Mu`
public protocol UndeterminedForm: NounForm {}

extension NeedsDeterminer: UndeterminedForm {}
extension BarePlural: UndeterminedForm {}
extension Uncountable: UndeterminedForm {}

@available(*, unavailable, message: "a / the / my / this などは、1つの名詞に1つだけです")
extension Determined: UndeterminedForm {}

@available(*, unavailable, message: "代名詞に冠詞や所有格は付きません")
extension Pronominal: UndeterminedForm {}

@available(*, unavailable, message: "人の名前に冠詞や所有格は付けません")
extension ProperName: UndeterminedForm {}

@available(*, unavailable, message: "someone / something に冠詞や所有格は付きません")
extension Indefinite: UndeterminedForm {}

@available(*, unavailable, message: "目的語などを取る動名詞に、冠詞は付きません")
extension GerundForm: UndeterminedForm {}

/// a と every を付けられる形。可算名詞の単数だけです。
///
/// - 正: `a phone` / `every phone`
/// - 誤: `a phones` / `a water` / `every phones`
public protocol SingularCountForm: NounForm {}

extension NeedsDeterminer: SingularCountForm {}

@available(*, unavailable, message: "a / every は単数に付きます。複数形には付きません")
extension BarePlural: SingularCountForm {}

@available(*, unavailable, message: "不可算名詞に a / every は付きません")
extension Uncountable: SingularCountForm {}

@available(*, unavailable, message: "a / the / my / this などは、1つの名詞に1つだけです")
extension Determined: SingularCountForm {}

/// many を付けられる形。可算名詞の複数だけです。
///
/// - 正: `many phones`
/// - 誤: `many phone` / `many water`
public protocol PluralCountForm: NounForm {}

extension BarePlural: PluralCountForm {}

@available(*, unavailable, message: "many の後ろは複数形です。先に .plural() を付けます")
extension NeedsDeterminer: PluralCountForm {}

@available(*, unavailable, message: "不可算名詞には many ではなく much を使います")
extension Uncountable: PluralCountForm {}

/// much を付けられる形。不可算名詞だけです。
///
/// 肯定文の much は硬く聞こえます。否定文と疑問文でよく使います。
///
/// - 正: `She doesn't drink much water.`
/// - 誤: `much phones`
public protocol MassForm: NounForm {}

extension Uncountable: MassForm {}

@available(*, unavailable, message: "可算名詞には much ではなく many を使います")
extension NeedsDeterminer: MassForm {}

@available(*, unavailable, message: "可算名詞には much ではなく many を使います")
extension BarePlural: MassForm {}

/// 複数形にできる形。可算名詞だけです。
///
/// - 正: `phone.plural().the()` → the phones
/// - 誤: `water.plural()`
public protocol PluralizableForm: NounForm {}

extension NeedsDeterminer: PluralizableForm {}

@available(*, unavailable, message: "不可算名詞は複数形になりません")
extension Uncountable: PluralizableForm {}

@available(*, unavailable, message: "複数形にするのは限定詞より先です: phone.plural().the()")
extension Determined: PluralizableForm {}

/// this と一緒に使える数。単数だけです。
///
/// - 正: `this phone` / `this water`
/// - 誤: `this phones`
public protocol TakesThis: GrammaticalNumber {}
extension Singular: TakesThis {}
@available(*, unavailable, message: "複数形には this ではなく these を使います")
extension Plural: TakesThis {}

/// these と一緒に使える数。複数だけです。
///
/// - 正: `these phones`
/// - 誤: `these phone`
public protocol TakesThese: GrammaticalNumber {}
extension Plural: TakesThese {}
@available(*, unavailable, message: "単数には these ではなく this を使います")
extension Singular: TakesThese {}

// MARK: - 付け方

extension NounPhrase where Form: PluralizableForm {
  /// 複数形にします: phones, children
  public func plural() -> some NounPhrase<BarePlural, Plural, Referent> {
    ModifiedNounPhrase<Self, BarePlural, Plural>(content: self) { content, environment in
      var environment = environment
      environment.isPlural = true
      return content._resolve(in: environment)
    }
  }
}

extension NounPhrase where Form: SingularCountForm {
  /// 不定冠詞: a phone, an old phone。a と an は、すぐ後ろの単語の音で決まります。
  public func a() -> some NounPhrase<Determined, Number, Referent> { determined(by: .indefinite) }
  /// every phone。意味は「すべて」でも、文法では単数です。
  public func every() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("every")) }
}

extension NounPhrase where Form: PluralCountForm {
  /// many phones
  public func many() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("many")) }
}

extension NounPhrase where Form: MassForm {
  /// much water
  public func much() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("much")) }
}

extension NounPhrase where Form: UndeterminedForm, Number: TakesThis {
  /// this phone
  public func this() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("this")) }
}

extension NounPhrase where Form: UndeterminedForm, Number: TakesThese {
  /// these phones
  public func these() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("these")) }
}

extension NounPhrase where Form: UndeterminedForm {
  /// 定冠詞: the phone, the phones, the water
  public func the() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("the")) }
  public func my() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("my")) }
  public func your() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("your")) }
  public func his() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("his")) }
  public func her() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("her")) }
  public func its() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("its")) }
  public func our() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("our")) }
  public func their() -> some NounPhrase<Determined, Number, Referent> { determined(by: .word("their")) }
}

enum Determiner: Sendable, Hashable {
  /// "a" or "an", decided by the next word.
  case indefinite
  case word(String)
}

extension NounPhrase {
  private func determined(by determiner: Determiner) -> some NounPhrase<Determined, Number, Referent> {
    attaching(Determined.self) { phrase, _ in phrase.determiner = determiner }
  }
}
