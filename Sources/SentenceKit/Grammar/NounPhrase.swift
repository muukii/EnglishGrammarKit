/// 名詞句。名詞と、それにかかるものすべてです。
///
/// 3つの型で、文法上の性質を表します。
///
/// - `Form`: 今の形。冠詞が要るか、形容詞が付くかが決まります（``NounForm``）。
/// - `Number`: 単数か複数か（``GrammaticalNumber``）。
/// - `Referent`: 人か物か（``ReferentKind``）。
///
/// SwiftUIの `View` のように、`body` でほかの名詞句を返して、自分の部品を作れます。
///
/// ```swift
/// phone                   // NounPhrase<NeedsDeterminer, Singular, Thing>  まだ文に入れられない
/// phone.the()             // NounPhrase<Determined, Singular, Thing>       the phone
/// phone.plural()          // NounPhrase<BarePlural, Plural, Thing>         phones
/// ```
public protocol NounPhrase<Form, Number, Referent>: Antecedent {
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
}

// MARK: - 名詞の種類

/// 可算名詞。数えられる名詞です。
///
/// 単数のままでは文に入れられません。a / the / my などが必要です。
///
/// - 正: `buy a phone` / `buy phones`
/// - 誤: `buy phone` → 冠詞などがない
///
/// 単語は値として足します。人か物かと、不規則な複数形、つづりと違う最初の音だけを書きます。
///
/// ```swift
/// let keyboard = CountableNoun<Thing>("keyboard")
/// let child = CountableNoun<Person>("child", plural: "children")
/// let hour = CountableNoun<Thing>("hour", sound: .vowel)
/// ```
public struct CountableNoun<Referent: ReferentKind>: NounPhrase {
  public typealias Form = NeedsDeterminer
  public typealias Number = Singular

  let singular: Word
  let plural: Word

  /// - Parameters:
  ///   - singular: 単数形。
  ///   - plural: 不規則な複数形。省くと、つづりの規則で作ります。
  ///   - sound: 最初の音。a と an を分けます。省くと、つづりから決めます。
  public init(_ singular: String, plural: String? = nil, sound: InitialSound? = nil) {
    self.singular = Word(singular, sound: sound)
    self.plural = Word(plural ?? Spelling.addingS(to: singular), sound: sound)
  }

  public var body: Self { self }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(
      head: .word(environment.isPlural ? plural : singular),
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
/// coffee のように、意味によって数えることもある名詞は、可算名詞としても定義できます。
public struct UncountableNoun: NounPhrase {
  public typealias Form = Uncountable
  public typealias Number = Singular
  public typealias Referent = Thing

  let word: Word

  public init(_ word: String, sound: InitialSound? = nil) { self.word = Word(word, sound: sound) }

  public var body: Self { self }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(head: .word(word), agreement: .thirdSingular)
  }
}

/// 本来の目的で行く場所を表す名詞。to / at / from の後ろで、冠詞が要りません。
///
/// - 正: `go to school`（学ぶために行く） / `go to the school`（その建物に行く）
/// - 誤: `buy school` → 前置詞の後ろでなければ、ふつうの可算名詞と同じ
public struct ActivityPlaceNoun: NounPhrase {
  public typealias Form = NeedsDeterminer
  public typealias Number = Singular
  public typealias Referent = Thing

  public let body: CountableNoun<Thing>

  public init(_ singular: String) { body = CountableNoun(singular) }
}

/// 人の名前。冠詞も形容詞も付けません。
///
/// - 正: `Mu left.`
/// - 誤: `The Mu left.`
public struct Name: NounPhrase {
  public typealias Form = ProperName
  public typealias Number = Singular
  public typealias Referent = Person

  let word: Word

  public init(_ name: String) { word = Word(name) }

  public var body: Self { self }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(head: .word(word), agreement: .thirdSingular)
  }
}

/// 不定代名詞。だれか、何かを指します。冠詞は付かず、前に形容詞も置けません。
///
/// 動詞は単数に合わせます。人を受け直すときは、ふつう they / them / their を使います。
///
/// - 正: `Someone left their phone.`
/// - 誤: `The someone left.`
public struct IndefinitePronoun<Referent: ReferentKind>: NounPhrase {
  public typealias Form = Indefinite
  public typealias Number = Singular

  let word: Word

  init(_ word: String) { self.word = Word(word) }

  public var body: Self { self }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(head: .word(word), agreement: .thirdSingular)
  }
}

/// 人称代名詞。冠詞も形容詞も付きません。
///
/// 主格と目的格は、置く場所から自動で決まります。`she` を目的語に渡せば her になります。
///
/// - 正: `She likes him.` ← `Like(subject: she, object: he)`
/// - 誤: `Old she left.`
public struct Pronoun<Number: GrammaticalNumber, Referent: ReferentKind>: NounPhrase {
  public typealias Form = Pronominal

  let subjective: Word
  let objective: Word
  let agreement: Agreement

  init(_ subjective: String, _ objective: String, _ agreement: Agreement) {
    self.subjective = Word(subjective)
    self.objective = Word(objective)
    self.agreement = agreement
  }

  public var body: Self { self }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(
      head: .word(environment.grammaticalCase == .subjective ? subjective : objective),
      agreement: agreement,
      isPronoun: true
    )
  }
}
