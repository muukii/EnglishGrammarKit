/// 名詞句。名詞と、それにかかるものすべてです。
///
/// 3つの型で、文法上の性質を表します。
///
/// - `Form`: 今の形。冠詞が要るか、形容詞が付くかが決まります（``NounForm``）。
/// - `Number`: 単数か複数か（``GrammaticalNumber``）。
/// - `Referent`: 人か物か（``ReferentKind``）。
///
/// 書いたことは、すべて型に残ります。
///
/// ```swift
/// Phone()                 // Phone                                      まだ文に入れられない
/// Phone().the()           // DeterminedNoun<Phone, The>                 the phone
/// Phone().the().old()     // ModifiedNoun<DeterminedNoun<Phone, The>, Old>  the old phone
/// Phone().plural()        // PluralNoun<Phone>                          phones
/// ```
///
/// SwiftUIの `View` のように、`body` でほかの名詞句を返して、自分の部品を作れます。
public protocol NounPhrase<Form, Number, Referent>: Argument, Antecedent {
  associatedtype Form: NounForm
  associatedtype Body: NounPhrase
  where Body.Form == Form, Body.Number == Number, Body.Referent == Referent

  var body: Body { get }

  /// Implemented by the building blocks of this library. Types that provide `body` don't need it.
  func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase
}

extension NounPhrase {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    body._resolve(in: environment)
  }

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase {
    _resolve(in: environment.argument(grammaticalCase))
  }
}

/// A noun phrase that resolves by itself instead of having a `body`, like SwiftUI's `Text`.
public protocol _PrimitiveNounPhrase: NounPhrase where Body == Self {}
extension _PrimitiveNounPhrase {
  public var body: Self { self }
}

// MARK: - 名詞の種類

/// 物や動物、場所などを指す名詞。関係代名詞は which か that です。
///
/// - 正: `the phone which he left`
/// - 誤: `the phone who he left`
public protocol ThingNoun: NounPhrase where Referent == Thing {}

/// 人を指す名詞。関係代名詞は who か that です。
///
/// - 正: `the man who left`
/// - 誤: `the man which left`
public protocol PersonNoun: NounPhrase where Referent == Person {}

/// 可算名詞。数えられる名詞です。
///
/// 単数のままでは文に入れられません。a / the / my などが必要です。
///
/// - 正: `buy a phone` / `buy phones`
/// - 誤: `buy phone` → 冠詞などがない
///
/// 単語は1語が1つの型です。人か物かと、不規則な複数形、つづりと違う最初の音だけを書きます。
///
/// ```swift
/// struct Keyboard: CountableNoun, ThingNoun { static let forms = CountableForms("keyboard") }
/// struct Child: CountableNoun, PersonNoun { static let forms = CountableForms("child", plural: "children") }
/// struct Hour: CountableNoun, ThingNoun { static let forms = CountableForms("hour", sound: .vowel) }
/// ```
public protocol CountableNoun: _PrimitiveNounPhrase where Form == NeedsDeterminer, Number == Singular {
  static var forms: CountableForms { get }
}

extension CountableNoun {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(
      head: .word(environment.isPlural ? Self.forms.plural : Self.forms.singular),
      agreement: environment.isPlural ? .thirdPlural : .thirdSingular
    )
  }
}

/// 不可算名詞。数えられない名詞です。
///
/// 冠詞なしで文に入れられます。a は付かず、複数形にもなりません。
///
/// - 正: `drink water` / `drink the water`
/// - 誤: `drink a water` / `drink waters` → 数えられない
///
/// ```swift
/// struct Advice: UncountableNoun { static let word = Word("advice") }
/// ```
///
/// coffee のように、意味によって数えることもある名詞は、可算名詞としても定義できます。
public protocol UncountableNoun: _PrimitiveNounPhrase, ThingNoun where Form == Uncountable, Number == Singular {
  static var word: Word { get }
}

extension UncountableNoun {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(head: .word(Self.word), agreement: .thirdSingular)
  }
}

/// 本来の目的で行く場所を表す名詞。to / at / from の後ろで、冠詞が要りません。
///
/// - 正: `go to school`（学ぶために行く） / `go to the school`（その建物に行く）
/// - 誤: `buy school` → 前置詞の後ろでなければ、ふつうの可算名詞と同じ
public protocol ActivityPlaceNoun: CountableNoun, ThingNoun {}

/// 人の名前。冠詞も形容詞も付けません。
///
/// - 正: `Mu left.`
/// - 誤: `The Mu left.`
///
/// ```swift
/// struct Emma: Name { static let word = Word("Emma") }
/// ```
public protocol Name: _PrimitiveNounPhrase, PersonNoun where Form == ProperName, Number == Singular {
  static var word: Word { get }
}

extension Name {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(head: .word(Self.word), agreement: .thirdSingular)
  }
}

/// 不定代名詞。だれか、何かを指します。冠詞は付かず、前に形容詞も置けません。
///
/// 動詞は単数に合わせます。人を受け直すときは、ふつう they / them / their を使います。
///
/// - 正: `Someone left their phone.`
/// - 誤: `The someone left.`
public protocol IndefinitePronoun: _PrimitiveNounPhrase where Form == Indefinite, Number == Singular {
  static var word: Word { get }
}

extension IndefinitePronoun {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(head: .word(Self.word), agreement: .thirdSingular)
  }
}

/// 人称代名詞。冠詞も形容詞も付きません。
///
/// 主格と目的格は、置く場所から自動で決まります。`She()` を目的語に渡せば her になります。
///
/// - 正: `She likes him.` ← `Like(subject: She(), object: He())`
/// - 誤: `Old she left.`
public protocol PersonalPronoun: _PrimitiveNounPhrase where Form == Pronominal {
  static var forms: PronounForms { get }
}

extension PersonalPronoun {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    let forms = Self.forms
    return _ResolvedNounPhrase(
      head: .word(environment.grammaticalCase == .subjective ? forms.subjective : forms.objective),
      agreement: forms.agreement,
      isPronoun: true
    )
  }
}

// MARK: - 名詞にかかるもの

/// 名詞にかかる語や句。形容詞、前置詞句、関係代名詞の節です。
///
/// 名詞の形も数も変えません。外しても、名詞句はそのまま使えます。
public protocol NounModifier: Sendable {
  func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment)
}

/// 形容詞などが付いた名詞句: the **old** phone
public struct ModifiedNoun<Content: NounPhrase, Modifier: NounModifier>: _PrimitiveNounPhrase {
  public typealias Form = Content.Form
  public typealias Number = Content.Number
  public typealias Referent = Content.Referent

  let content: Content
  let modifier: Modifier

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    var phrase = content._resolve(in: environment)
    modifier._attach(to: &phrase, in: environment)
    return phrase
  }
}

extension NounPhrase {
  func modified<M: NounModifier>(_ modifier: M) -> ModifiedNoun<Self, M> {
    ModifiedNoun(content: self, modifier: modifier)
  }
}
