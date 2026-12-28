// 動詞の分類。
//
// 動詞は、取れる形の数だけ protocol に準拠します。eat は自動詞でも他動詞でもあるので、両方です。
//
//     struct EatVerb: IntransitiveVerb, TransitiveVerb { … }
//
// 日本の学校文法に合わせて5文型で分けています。be + 場所と put + 場所は、7文型で分ける文法書の
// SVA と SVOA にあたります。

/// 動詞。どの protocol に準拠しているかが、その動詞の使い方です。
///
/// 動詞は関数のように呼びます。目的語などを渡すと、動詞句になります。
///
/// ```swift
/// struct DrinkVerb: IntransitiveVerb, TransitiveVerb {
///   static let forms = VerbForms("drink", past: "drank")
/// }
/// let Drink = DrinkVerb()
///
/// Drink(object: Coffee())  // drink coffee
/// ```
public protocol Verb: Word {
  /// 動詞の活用。
  static var forms: VerbForms { get }
}

// MARK: - 5文型

/// 自動詞（第1文型 SV）。目的語を取りません。
///
/// - 正: `She sleeps.`
/// - 誤: `She sleeps the bed.` → 目的語は取れない
public protocol IntransitiveVerb: Verb {}

/// 連結動詞（第2文型 SVC）。主語と補語をつなぎます。不完全自動詞とも呼びます。
///
/// - 正: `She looks happy.`
/// - 誤: `She looks.` → 補語がない
public protocol LinkingVerb: Verb {}

/// 名詞も補語にできる連結動詞: be, become
///
/// look と seem の後ろの名詞には、ふつう like や to be を足します。
/// 英国では省くこともありますが、ここでは通しません。
///
/// - 正: `She became a teacher.`
/// - 誤: `She looks a teacher.` → look like a teacher
public protocol NominalLinkingVerb: LinkingVerb {}

/// 他動詞（第3文型 SVO）。目的語が必要です。
///
/// - 正: `She likes music.`
/// - 誤: `She likes.` → 目的語がない
public protocol TransitiveVerb: Verb {
  /// Whether two nouns after the verb can be two objects, and whether they can be an object and its complement.
  associatedtype _TakesTwoObjects: Sendable = _No
  associatedtype _TakesNounComplement: Sendable = _No
}

public enum _Yes: Sendable {}
public enum _No: Sendable {}

/// 動名詞を目的語に取れる動詞: enjoy, discuss, like
///
/// - 正: `She enjoys buying gifts.`
/// - 誤: `She enjoys to buy gifts.`
public protocol TakesGerund: TransitiveVerb {}

/// to 不定詞を目的語に取れる動詞: want, help, like
///
/// - 正: `She wants to buy a gift.`
/// - 誤: `She wants buying a gift.`
public protocol TakesToInfinitive: TransitiveVerb {}

/// 授与動詞（第4文型 SVOO）。間接目的語と直接目的語を取れます。
///
/// 第3文型にも書き換えられ、そのときの前置詞で ``GiveTypeVerb`` と ``BuyTypeVerb`` に分かれます。
///
/// - 正: `She gave him a book.`
/// - 誤: `She used him a book.` → use は授与動詞ではない
public protocol DitransitiveVerb: TransitiveVerb where _TakesTwoObjects == _Yes {}

/// 目的語と、目的語を説明する補語を取れる動詞（第5文型 SVOC）。不完全他動詞とも呼びます。
///
/// 補語は目的語を説明します。him = happy の関係です。
///
/// - 正: `She made him happy.`
/// - 誤: `She used him happy.` → use は補語を取れない
public protocol ComplexTransitiveVerb: TransitiveVerb where _TakesNounComplement == _Yes {}

/// 目的語のあとに、動詞の原形を続けられる動詞（第5文型 SVOC の一種）。
///
/// 目的語が、後ろの動詞の意味上の主語になります。him = go の人です。to は付きません。
///
/// - 正: `She saw him go.` / `She made him go.`
/// - 誤: `She saw him to go.` / `She used him go.`
public protocol TakesBareInfinitive: TransitiveVerb {}

/// 知覚動詞: see, watch
///
/// - 正: `She watched him open the box.`（開けるところを終わりまで見た）
public protocol PerceptionVerb: TakesBareInfinitive {}

/// 使役動詞: make
///
/// - 正: `She made him open the box.`（開けさせた）
public protocol CausativeVerb: TakesBareInfinitive {}

/// 形式主語の it を取れる連結動詞: be, seem, become
///
/// - 正: `It is great to watch movies.` / `It seems good to wait.`
public protocol TakesFormalSubject: LinkingVerb {}

// MARK: - 前置詞との相性

/// give 型の授与動詞。第3文型にすると、受け手は to で表します。
///
/// 受け手は1人だけなので、2つの形のどちらかを選びます。
///
/// - 正: `She gave him a book.` = `She gave a book to him.`
/// - 誤: `She gave him a book to her.` → 受け手が2人いる
public protocol GiveTypeVerb: DitransitiveVerb {}

/// buy 型の授与動詞。第3文型にすると、受け手は for で表します。
///
/// - 正: `She bought him a book.` = `She bought a book for him.`
/// - 誤: `She bought a book to him.`
public protocol BuyTypeVerb: DitransitiveVerb {}

/// 移動の動詞。行き先を to や home で表せます。
///
/// - 正: `She went to school.` / `She went home.`
/// - 誤: `She studied home.` → studied at home
public protocol MotionVerb: IntransitiveVerb, TakesTo, TakesDirectionAdverb {}

/// home のような、行き先を表す副詞を取れる動詞。
///
/// arrive は to を取りませんが、home は取れます。
///
/// - 正: `She went home.` / `She arrived home.`
/// - 誤: `She studied home.` → studied at home
public protocol TakesDirectionAdverb: Verb {}

/// 行き先や話し相手を to で表せる動詞。
///
/// - 正: `She went to the city.` / `She talked to him.`
/// - 誤: `She arrived to the city.` → arrived in the city
public protocol TakesTo: Verb {}

/// 話題を about で表せる動詞。
///
/// - 正: `She talked about the movie.`
/// - 誤: `She discussed about the movie.` → discuss は他動詞
public protocol TakesAbout: Verb {}

/// 決まった前置詞で相手を表せる動詞: listen to, wait for, look at, write to
///
/// 日本語の「〜を」につられて、前置詞を忘れやすい動詞です。
///
/// - 正: `She listens to music.`
/// - 誤: `She listens music.`
public protocol PrepositionalVerb: Verb {}

/// to で相手を表す動詞: listen to, write to
public protocol TakesObjectWithTo: PrepositionalVerb {}
/// for で相手を表す動詞: wait for
public protocol TakesObjectWithFor: PrepositionalVerb {}
/// at で相手を表す動詞: look at
public protocol TakesObjectWithAt: PrepositionalVerb {}

/// 目的語のほかに、場所も必要な動詞（SVOA）。
///
/// - 正: `She put the phone on the table.`
/// - 誤: `She put the phone.` → どこに、がない
public protocol PlacementVerb: Verb {}
