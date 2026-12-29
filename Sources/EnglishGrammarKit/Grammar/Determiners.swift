// 限定詞。a / the / my / this / every / many など、名詞の一番前に付く語です。
//
// 学校文法では、冠詞（a / the）、所有格（my）、指示形容詞（this）などに分かれます。
// どれも同じ場所を取り合うので、ここではまとめて限定詞として扱います。

/// 限定詞。名詞の前に1つだけ付きます: the, a, my, this, every, many
///
/// 単語は1語が1つの型です。数が決まっていて増えないので、自分では足せません。
///
/// 用語: determiner（限定詞）。文法の用語です。Bloomfield が1933年に使い始めたとされます。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)
public protocol Determiner: Word {
  static var _determiner: _Determiner { get }
}

/// 限定詞が付いて、名詞句になったもの: **the** phone
///
/// phone は語、the phone は句です。限定詞が、語を句に変えます。
///
/// 形容詞や前置詞句は、いつ付けても限定詞の内側に入ります: the [old phone]
///
/// 用語: このパッケージの名前です。限定詞の付いた名詞句です。限定詞を中心とみて、限定詞句（determiner phrase）と呼ぶ立場もあります。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)
public struct DeterminedNoun<Content: NounHeaded, D: Determiner>: _PrimitiveNounPhrase {
  public typealias Form = Determined
  public typealias Number = Content.Number
  public typealias Referent = Content.Referent
  public typealias _SubjectDemand = Content._SubjectDemand

  let content: Content

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    var phrase = content._resolve(in: environment)
    phrase.determiner = D._determiner
    return phrase
  }
}

/// 複数形: phone**s**
///
/// 複数形は、限定詞がなくても名詞句です。the や my を付けることもできます。
/// 語の形なので、いつ付けても名詞のすぐ外側に入ります: the [old [phone-s]]
///
/// 用語: このパッケージの名前です。複数形（plural）の名詞です。
///
/// 出典: [Grammatical number, Wikipedia](https://en.wikipedia.org/wiki/Grammatical_number)
public struct PluralNoun<Content: NounHeaded>: _PrimitiveNounPhrase {
  public typealias Form = BarePlural
  public typealias Number = Plural
  public typealias Referent = Content.Referent

  let content: Content

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    var environment = environment
    environment.isPlural = true
    return content._resolve(in: environment)
  }
}

extension DeterminedNoun {
  /// Puts a modifier inside the determiner.
  func inserting<M: Adjectival>(_ modifier: M) -> DeterminedNoun<ModifiedNoun<Content, M>, D> {
    DeterminedNoun<ModifiedNoun<Content, M>, D>(content: content.modified(modifier))
  }
}

// MARK: - 形ごとの制限

/// 限定詞を付けられる形。1つの名詞に付くのは1つだけです。
///
/// - 正: `the phone` / `my phone`
/// - 誤: `the my phone` / `the she` / `the Emma`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public protocol UndeterminedForm: NounForm {}

@available(*, unavailable, message: "限定詞は、that の節や to 不定詞より先に付けます: The { Phone() }.that { … }")
extension Described: UndeterminedForm {}

extension NeedsDeterminer: UndeterminedForm {}
extension BarePlural: UndeterminedForm {}
extension Uncountable: UndeterminedForm {}

@available(*, unavailable, message: "a / the / my / this などは、1つの名詞に1つだけです")
extension Determined: UndeterminedForm {}

@available(*, unavailable, message: "代名詞に冠詞や所有格は付きません")
extension Pronominal: UndeterminedForm {}

@available(*, unavailable, message: "固有名詞に冠詞や所有格は付けません")
extension ProperName: UndeterminedForm {}

@available(*, unavailable, message: "someone / something に冠詞や所有格は付きません")
extension Indefinite: UndeterminedForm {}

/// a と every を付けられる形。可算名詞の単数だけです。
///
/// - 正: `a phone` / `every phone`
/// - 誤: `a phones` / `a water` / `every phones`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public protocol SingularCountForm: NounForm {}

@available(*, unavailable, message: "限定詞は、that の節や to 不定詞より先に付けます: The { Phone() }.that { … }")
extension Described: SingularCountForm {}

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
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public protocol PluralCountForm: NounForm {}

@available(*, unavailable, message: "限定詞は、that の節や to 不定詞より先に付けます: The { Phone() }.that { … }")
extension Described: PluralCountForm {}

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
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public protocol MassForm: NounForm {}

@available(*, unavailable, message: "限定詞は、that の節や to 不定詞より先に付けます: The { Phone() }.that { … }")
extension Described: MassForm {}

extension Uncountable: MassForm {}

@available(*, unavailable, message: "可算名詞には much ではなく many を使います")
extension NeedsDeterminer: MassForm {}

@available(*, unavailable, message: "可算名詞には much ではなく many を使います")
extension BarePlural: MassForm {}

/// 複数形にできる形。可算名詞だけです。
///
/// - 正: `Phone().plural().the()` → the phones
/// - 誤: `Water().plural()`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public protocol PluralizableForm: NounForm {}

@available(*, unavailable, message: "複数形にするのは、that の節や to 不定詞より先です: Phone().plural().that { … }")
extension Described: PluralizableForm {}

extension NeedsDeterminer: PluralizableForm {}

@available(*, unavailable, message: "不可算名詞は複数形になりません")
extension Uncountable: PluralizableForm {}

@available(*, unavailable, message: "複数形にするのは限定詞より先です: The { Phone().plural() }")
extension Determined: PluralizableForm {}

/// this と一緒に使える数。単数だけです。
///
/// - 正: `this phone` / `this water`
/// - 誤: `this phones`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public protocol TakesThis: GrammaticalNumber {}
extension Singular: TakesThis {}
@available(*, unavailable, message: "複数形には this ではなく these を使います")
extension Plural: TakesThis {}

/// these と一緒に使える数。複数だけです。
///
/// - 正: `these phones`
/// - 誤: `these phone`
///
/// 用語: このパッケージの名前です。名詞の種類と限定詞の組み合わせの規則を、形の名前にしました。
///
/// 出典: [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)、[Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
public protocol TakesThese: GrammaticalNumber {}
extension Plural: TakesThese {}
@available(*, unavailable, message: "単数には these ではなく this を使います")
extension Singular: TakesThese {}

// MARK: - 付け方

extension NounHeaded {
  func determined<D: Determiner>(by _: D.Type) -> DeterminedNoun<Self, D> {
    DeterminedNoun(content: self)
  }
}

extension NounHeaded where Form: PluralizableForm {
  /// 複数形にします: phones, children
  public func plural() -> PluralNoun<Self> { PluralNoun(content: self) }
}

extension _BareSingular {
  /// 複数形にします。形容詞のあとで付けても、名詞のすぐ外側に入ります。
  public func plural() -> _Plural { _plural() }
}

extension NounHeaded where Form: SingularCountForm {
  /// 不定冠詞: a phone, an old phone。a と an は、すぐ後ろの単語の音で決まります。
  public func a() -> DeterminedNoun<Self, IndefiniteArticle> { determined(by: IndefiniteArticle.self) }
  /// every phone。意味は「すべて」でも、文法では単数です。
  public func every() -> DeterminedNoun<Self, Every> { determined(by: Every.self) }
}

extension NounHeaded where Form: PluralCountForm {
  /// many phones
  public func many() -> DeterminedNoun<Self, Many> { determined(by: Many.self) }
}

extension NounHeaded where Form: MassForm {
  /// much water
  public func much() -> DeterminedNoun<Self, Much> { determined(by: Much.self) }
}

extension NounHeaded where Form: UndeterminedForm, Number: TakesThis {
  /// this phone
  public func this() -> DeterminedNoun<Self, This> { determined(by: This.self) }
}

extension NounHeaded where Form: UndeterminedForm, Number: TakesThese {
  /// these phones
  public func these() -> DeterminedNoun<Self, These> { determined(by: These.self) }
}

extension NounHeaded where Form: UndeterminedForm {
  /// 定冠詞: the phone, the phones, the water
  public func the() -> DeterminedNoun<Self, The> { determined(by: The.self) }
  public func my() -> DeterminedNoun<Self, My> { determined(by: My.self) }
  public func your() -> DeterminedNoun<Self, Your> { determined(by: Your.self) }
  public func his() -> DeterminedNoun<Self, His> { determined(by: His.self) }
  public func her() -> DeterminedNoun<Self, Her> { determined(by: Her.self) }
  public func its() -> DeterminedNoun<Self, Its> { determined(by: Its.self) }
  public func our() -> DeterminedNoun<Self, Our> { determined(by: Our.self) }
  public func their() -> DeterminedNoun<Self, Their> { determined(by: Their.self) }
}

// MARK: - 名詞を、限定詞の中に書く形

/// A determiner that goes with every kind of noun: the, my.
public protocol _GeneralDeterminer: Determiner {}
/// A determiner that needs a singular countable noun: a, every.
public protocol _SingularDeterminer: Determiner {}

extension _GeneralDeterminer {
  /// 名詞に限定詞を付けます。`Phone().the()` と同じ型です。
  ///
  /// - 正: `The { Phone().old() }` → the old phone
  public func callAsFunction<N: NounHeaded>(_ noun: () -> N) -> DeterminedNoun<N, Self>
  where N.Form: UndeterminedForm { noun().determined(by: Self.self) }
}

extension _SingularDeterminer {
  /// 可算名詞の単数に付けます。`Phone().a()` と同じ型です。
  ///
  /// - 正: `A { Phone().old() }` → an old phone
  /// - 誤: `A { Water() }`
  public func callAsFunction<N: NounHeaded>(_ noun: () -> N) -> DeterminedNoun<N, Self>
  where N.Form: SingularCountForm { noun().determined(by: Self.self) }
}

extension Many {
  /// - 正: `Many { Phone().plural() }` → many phones
  public func callAsFunction<N: NounHeaded>(_ noun: () -> N) -> DeterminedNoun<N, Self>
  where N.Form: PluralCountForm { noun().determined(by: Self.self) }
}

extension Much {
  /// - 正: `Much { Water() }` → much water
  public func callAsFunction<N: NounHeaded>(_ noun: () -> N) -> DeterminedNoun<N, Self>
  where N.Form: MassForm { noun().determined(by: Self.self) }
}

extension This {
  /// - 正: `This { Phone() }` → this phone
  public func callAsFunction<N: NounHeaded>(_ noun: () -> N) -> DeterminedNoun<N, Self>
  where N.Form: UndeterminedForm, N.Number: TakesThis { noun().determined(by: Self.self) }
}

extension These {
  /// - 正: `These { Phone().plural() }` → these phones
  public func callAsFunction<N: NounHeaded>(_ noun: () -> N) -> DeterminedNoun<N, Self>
  where N.Form: UndeterminedForm, N.Number: TakesThese { noun().determined(by: Self.self) }
}
