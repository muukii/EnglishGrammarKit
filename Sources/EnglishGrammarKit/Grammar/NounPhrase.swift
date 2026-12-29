// 名詞と名詞句。
//
//     Phone()              語（Noun）        まだ文に入れられない
//     Phone().old()        名詞と形容詞       まだ文に入れられない
//     Phone().the()        句（NounPhrase）   主語や目的語になれる
//     Phone().the().old()  句（NounPhrase）

/// 名詞を中心にしたまとまり。名詞1語か、名詞句か、その途中（old phone）です。
///
/// 3つの型で、文法上の性質を表します。
///
/// - `Form`: 今の形。限定詞や形容詞が付くかが決まります（``NounForm``）。
/// - `Number`: 単数か複数か（``GrammaticalNumber``）。
/// - `Referent`: 人か物か（``ReferentKind``）。
///
/// 書いたことは、すべて型に残ります。
///
/// ```swift
/// Phone()                 // Phone
/// Phone().the()           // DeterminedNoun<Phone, The>
/// Phone().the().old()     // DeterminedNoun<ModifiedNoun<Phone, Old>, The>
/// Phone().old().the()     // DeterminedNoun<ModifiedNoun<Phone, Old>, The>
/// Phone().plural()        // PluralNoun<Phone>
/// ```
///
/// 書く順は自由ですが、型は文法のまとまりの順になります。内側から、複数形、形容詞や前置詞句、限定詞、
/// 関係代名詞の節や to 不定詞です: `[[the [old phone]] that he left]`
///
/// old phone のような途中の形を、N′（エヌバー）と呼ぶ文法書もあります。
public protocol NounHeaded<Form, Number, Referent>: Constituent, Antecedent, _DemandsSubject {
  associatedtype Form: NounForm

  /// Implemented by the building blocks of this library.
  func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase
}

// Between people, a complement agrees with its subject in number: "They are teachers."
extension NounHeaded where Number == Singular { public typealias _SubjectDemand = Referent._One }
extension NounHeaded where Number == Plural { public typealias _SubjectDemand = Referent._Many }

// MARK: - 名詞句

/// 名詞句。名詞の働きをする、完成したまとまりです。
///
/// 名詞句になるのは、次のどれかです。
///
/// - 限定詞が付いたもの（``DeterminedNoun``）: the phone
/// - 複数形（``PluralNoun``）: phones
/// - 不可算名詞（``UncountableNoun``）: music
/// - 固有名詞（``ProperNoun``）: Emma
/// - 代名詞（``Pronoun``）: she, someone
///
/// 可算名詞の単数だけは、1語では名詞句になりません。
///
/// - 正: `She bought a phone.` / `She bought phones.` / `She likes music.`
/// - 誤: `She bought phone.` → phone は名詞で、まだ名詞句ではない
///
/// SwiftUIの `View` のように、`body` でほかの名詞句を返して、自分の部品を作れます。
public protocol NounPhrase<Form, Number, Referent>: Phrase, NounHeaded, PrepositionObject, Complement {
  associatedtype Body: NounPhrase
  where Body.Form == Form, Body.Number == Number, Body.Referent == Referent

  var body: Body { get }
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

/// A singular countable noun that is still waiting for its determiner: "phone", "old phone".
///
/// The unavailable overloads for this protocol explain what is missing.
public protocol _BareSingular: NounHeaded where Form == NeedsDeterminer {
  /// The plural goes on the noun itself, inside everything that is already around it.
  associatedtype _Plural: NounPhrase = PluralNoun<Self>
  where _Plural.Form == BarePlural, _Plural.Number == Plural, _Plural.Referent == Referent
  func _plural() -> _Plural
}

extension _BareSingular where _Plural == PluralNoun<Self> {
  public func _plural() -> _Plural { PluralNoun(content: self) }
}

// MARK: - 名詞

/// 名詞。人や物の名前を表す語です。
///
/// 数えられるかどうかで、名詞句になる条件が変わります。
///
/// | 種類 | 1語で名詞句か | 例 |
/// |---|---|---|
/// | ``CountableNoun`` | いいえ | a phone, phones |
/// | ``UncountableNoun`` | はい | music |
/// | ``ProperNoun`` | はい | Emma |
public protocol Noun: Word, NounHeaded {}

/// 可算名詞。数えられる名詞です。
///
/// 1語では名詞句になりません。a / the / my などを付けるか、複数形にします。
///
/// - 正: `buy a phone` / `buy phones`
/// - 誤: `buy phone` → 限定詞がない
///
/// 単語は1語が1つの型です。人か物かと、不規則な複数形、つづりと違う最初の音だけを書きます。
///
/// ```swift
/// struct Keyboard: CountableNoun, RefersToThing { static let forms = CountableForms("keyboard") }
/// struct Child: CountableNoun, RefersToPerson { static let forms = CountableForms("child", plural: "children") }
/// struct Hour: CountableNoun, RefersToThing { static let forms = CountableForms("hour", sound: .vowel) }
/// ```
public protocol CountableNoun: Noun, _BareSingular where Number == Singular {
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

/// 本来の目的で行く場所を表す名詞。to / at / from の後ろで、冠詞が要りません。
///
/// - 正: `go to school`（学ぶために行く） / `go to the school`（その建物に行く）
/// - 誤: `buy school` → 前置詞の後ろでなければ、ふつうの可算名詞と同じ
public protocol ActivityPlaceNoun: CountableNoun, RefersToThing, _Argument {}

extension ActivityPlaceNoun {
  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase {
    _resolve(in: environment.argument(grammaticalCase))
  }
}

/// 不可算名詞。数えられない名詞です。
///
/// 1語で名詞句になります。a は付かず、複数形にもなりません。
///
/// - 正: `drink water` / `drink the water`
/// - 誤: `drink a water` / `drink waters` → 数えられない
///
/// ```swift
/// struct Advice: UncountableNoun { static let spelling = Spelling("advice") }
/// ```
///
/// coffee のような飲み物は、1杯ずつなら数えられます（``Serving``）。
public protocol UncountableNoun: Noun, _PrimitiveNounPhrase, RefersToThing where Form == Uncountable, Number == Singular {
  static var spelling: Spelling { get }
}

extension UncountableNoun {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(head: .word(Self.spelling), agreement: .thirdSingular)
  }
}

/// 飲み物。量で言うときは不可算名詞で、1杯ずつ数えるときは可算名詞です。
///
/// - 正: `She drinks coffee.` / `He treated her to a coffee.`
/// - 誤: `A { Coffee() }` → 1杯分にしてから数える: `A { Coffee().serving() }`
public protocol Beverage: UncountableNoun {}

extension Beverage {
  /// 1杯分にします: a coffee
  public func serving() -> Serving<Self> { Serving() }
}

/// 飲み物の1杯分。つづりは同じですが、可算名詞です: a coffee, coffees
///
/// - 正: `a coffee`
/// - 誤: `He bought a coffee.` を `A { Coffee() }` で書く → 量を言う不可算名詞に a は付かない
public struct Serving<Content: Beverage>: CountableNoun, RefersToThing {
  public static var forms: CountableForms { CountableForms(Content.spelling.text, sound: Content.spelling.sound) }

  init() {}
}

/// 固有名詞。1つだけのものの名前です。1語で名詞句になり、限定詞も形容詞も付けません。
///
/// the United States のように the が付く名前は、まだ書けません。
///
/// - 正: `Emma left.`
/// - 誤: `My Emma left.`
///
/// ```swift
/// struct Emma: ProperNoun, RefersToPerson { static let spelling = Spelling("Emma") }
/// struct Stockholm: ProperNoun, RefersToThing { static let spelling = Spelling("Stockholm") }
/// ```
public protocol ProperNoun: Noun, _PrimitiveNounPhrase where Form == ProperName, Number == Singular {
  static var spelling: Spelling { get }
}

extension ProperNoun {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(head: .word(Self.spelling), agreement: .thirdSingular)
  }
}

// MARK: - 代名詞

/// 代名詞。名詞句の代わりをする語です。1語で名詞句になり、限定詞は付きません。
///
/// - 正: `She left.`
/// - 誤: `The she left.`
public protocol Pronoun: Word, _PrimitiveNounPhrase {}

/// 人称代名詞。冠詞も形容詞も付きません。
///
/// 主格と目的格は、置く場所から自動で決まります。`She()` を目的語に渡せば her になります。
///
/// - 正: `She likes him.` ← `She().predicate(Like(object: He()))`
/// - 誤: `Old she left.`
public protocol PersonalPronoun: Pronoun where Form == Pronominal {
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

/// 不定代名詞。だれか、何かを指します。冠詞は付かず、前に形容詞も置けません。
///
/// 動詞は単数に合わせます。人を受け直すときは、ふつう they / them / their を使います。
///
/// - 正: `Someone left their phone.`
/// - 誤: `The someone left.`
public protocol IndefinitePronoun: Pronoun where Form == Indefinite, Number == Singular {
  static var spelling: Spelling { get }
}

extension IndefinitePronoun {
  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(head: .word(Self.spelling), agreement: .thirdSingular)
  }
}

// MARK: - 人か物か

/// 物や動物、場所などを指す語。関係代名詞は which か that です。
///
/// - 正: `the phone which he left`
/// - 誤: `the phone who he left`
public protocol RefersToThing: NounHeaded where Referent == Thing {}

/// 人を指す語。関係代名詞は who か that です。
///
/// - 正: `the man who left`
/// - 誤: `the man which left`
public protocol RefersToPerson: NounHeaded where Referent == Person {}

// MARK: - 名詞にかかるものが付いた形

/// 形容詞か前置詞句が付いた形: **old** phone, phone **on the table**
///
/// 限定詞は、この外側に付きます。a を先に書いても、型は a [old phone] の順です。
///
/// ```swift
/// Phone().a().old()  // DeterminedNoun<ModifiedNoun<Phone, Old>, IndefiniteArticle>
/// Phone().old().a()  // DeterminedNoun<ModifiedNoun<Phone, Old>, IndefiniteArticle>
/// ```
///
/// いくつも付けたときは、書いた順に外側へ重なります。
///
/// - 正: `She bought an old phone.`
/// - 誤: `She bought old phone.`
public struct ModifiedNoun<Content: NounHeaded, Modifier: Adjectival>: NounHeaded {
  public typealias Form = Content.Form
  public typealias Number = Content.Number
  public typealias Referent = Content.Referent
  public typealias _SubjectDemand = Content._SubjectDemand

  let content: Content
  let modifier: Modifier

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    var phrase = content._resolve(in: environment)
    modifier._attach(to: &phrase, in: environment)
    return phrase
  }
}

extension ModifiedNoun: _PrimitiveNounPhrase, NounPhrase, Phrase, PrepositionObject, Nominal, Complement,
  _OrdinarySubject, SubjectPosition, _Argument, _ComplementPosition
where Content: NounPhrase {}

extension ModifiedNoun: _BareSingular where Content: _BareSingular {
  public typealias _Plural = ModifiedNoun<Content._Plural, Modifier>
  public func _plural() -> _Plural { ModifiedNoun<Content._Plural, Modifier>(content: content._plural(), modifier: modifier) }
}

extension NounHeaded {
  func modified<M: Adjectival>(_ modifier: M) -> ModifiedNoun<Self, M> {
    ModifiedNoun(content: self, modifier: modifier)
  }
}

/// 名詞句を、関係代名詞の節か to 不定詞で、後ろから説明した形: the phone **that he left**, a book **to read**
///
/// 節の中の空いた場所（``Gap``）は、説明されている名詞句（先行詞）の型を覚えています。
/// だから、形容詞や限定詞は、節より先に付けます。
///
/// - 正: `Phone().the().old().that { He().predicate(Leave(object: $0)) }`
/// - 誤: `Phone().the().that { He().predicate(Leave(object: $0)) }.old()`
public struct DescribedNoun<Content: NounPhrase, Modifier: Adjectival>: _PrimitiveNounPhrase {
  public typealias Form = Described
  public typealias Number = Content.Number
  public typealias Referent = Content.Referent
  public typealias _SubjectDemand = Content._SubjectDemand

  let content: Content
  let modifier: Modifier

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    var phrase = content._resolve(in: environment)
    modifier._attach(to: &phrase, in: environment)
    return phrase
  }
}

extension NounPhrase {
  func described<M: Adjectival>(_ modifier: M) -> DescribedNoun<Self, M> {
    DescribedNoun(content: self, modifier: modifier)
  }
}
