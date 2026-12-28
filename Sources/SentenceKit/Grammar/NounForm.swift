// 名詞句の性質。
//
// 規則は protocol で、名詞の形は型で表します。形が規則に準拠していれば、その書き方ができます。
// 間違えやすい組み合わせは「利用できない準拠」として書き、理由をコンパイルエラーに出します。

// MARK: - 形

/// 名詞句が今どんな形をしているか。
///
/// 形ごとに、できることが違います。
///
/// | 形 | 例 | 主語・目的語 | the / my | a | 形容詞 |
/// |---|---|---|---|---|---|
/// | ``NeedsDeterminer`` | phone | × | ○ | ○ | ○ |
/// | ``BarePlural`` | phones | ○ | ○ | × | ○ |
/// | ``Uncountable`` | water | ○ | ○ | × | ○ |
/// | ``Determined`` | the phone | ○ | × | × | ○ |
/// | ``Pronominal`` | she | ○ | × | × | × |
/// | ``ProperName`` | Mu | ○ | × | × | × |
/// | ``Indefinite`` | someone | ○ | × | × | × |
/// | ``GerundForm`` | buying gifts | ○ | × | × | × |
public protocol NounForm: Sendable {}

/// 可算名詞の単数で、限定詞がまだない形: phone
///
/// - 正: `the phone` にしてから使う
/// - 誤: `She bought phone.`
public enum NeedsDeterminer: NounForm {}

/// 複数形で、限定詞がない形: phones
///
/// - 正: `She likes phones.`
/// - 誤: `She likes a phones.`
public enum BarePlural: NounForm {}

/// 不可算名詞で、限定詞がない形: water
///
/// - 正: `She likes water.`
/// - 誤: `She likes a water.`
public enum Uncountable: NounForm {}

/// 限定詞が付いた形: the phone, my phones, this water
///
/// - 正: `the old phone`（形容詞はまだ付く）
/// - 誤: `the my phone`（限定詞はもう付かない）
public enum Determined: NounForm {}

/// 代名詞の形: she, it
///
/// - 正: `She left.`
/// - 誤: `The she left.`
public enum Pronominal: NounForm {}

/// 人の名前の形: Mu
///
/// - 正: `Mu left.`
/// - 誤: `My Mu left.`
public enum ProperName: NounForm {}

/// 不定代名詞の形: someone, something
///
/// 関係代名詞の節や前置詞句は付きます。
///
/// - 正: `someone that she likes`
/// - 誤: `the someone` / `old someone`
public enum Indefinite: NounForm {}

/// 動名詞の形: buying gifts
///
/// - 正: `Buying gifts is stressful.`
/// - 誤: `The buying gifts is stressful.`
public enum GerundForm: NounForm {}

// MARK: - 主語や目的語になれるか

/// 主語・目的語・補語になれる形。
///
/// 可算名詞の単数だけは、そのままではなれません。
///
/// - 正: `She bought a phone.` / `She bought phones.` / `She bought water.`
/// - 誤: `She bought phone.` → ``NeedsDeterminer`` は準拠していない
public protocol ArgumentForm: NounForm {}

extension BarePlural: ArgumentForm {}
extension Uncountable: ArgumentForm {}
extension Determined: ArgumentForm {}
extension Pronominal: ArgumentForm {}
extension ProperName: ArgumentForm {}
extension Indefinite: ArgumentForm {}
extension GerundForm: ArgumentForm {}

@available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
extension NeedsDeterminer: ArgumentForm {}

/// 第4文型の直接目的語になれる形。
///
/// 代名詞のときは、ふつう第3文型の give it to him にします。give him it と言う地域もありますが、
/// ここでは広く通じる形だけを通します。
///
/// - 正: `She gave him a book.` / `She gave it to him.`
/// - 誤: `She gave him it.`
public protocol DirectObjectForm: ArgumentForm {}

extension BarePlural: DirectObjectForm {}
extension Uncountable: DirectObjectForm {}
extension Determined: DirectObjectForm {}
extension ProperName: DirectObjectForm {}
extension Indefinite: DirectObjectForm {}
extension GerundForm: DirectObjectForm {}

@available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
extension NeedsDeterminer: DirectObjectForm {}

@available(*, unavailable, message: "直接目的語が代名詞のときは、give it to him の形にします")
extension Pronominal: DirectObjectForm {}

// MARK: - 数

/// 文法上の数。単数か複数かです。
public protocol GrammaticalNumber: Sendable {}

/// 単数。不可算名詞も、文法では単数として扱います: The water **is** good.
///
/// - 正: `this phone`
/// - 誤: `these phone`
public enum Singular: GrammaticalNumber {}

/// 複数。
///
/// - 正: `these phones`
/// - 誤: `this phones`
public enum Plural: GrammaticalNumber {}

// MARK: - 人か物か

/// 名詞が指すのが人か物か。関係代名詞の who と which を分けます。
public protocol ReferentKind: Sendable {}

/// 人。関係代名詞は who か that です。
///
/// - 正: `the man who left`
/// - 誤: `the man which left`
public enum Person: ReferentKind {}

/// 物や動物、場所など、人以外。関係代名詞は which か that です。
///
/// - 正: `the phone which he left`
/// - 誤: `the phone who he left`
public enum Thing: ReferentKind {}
