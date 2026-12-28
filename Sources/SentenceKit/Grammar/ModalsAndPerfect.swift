// 助動詞と現在完了。
//
// 動詞のまとまりでは、先頭の1語だけが時制を持ちます。並ぶ順番は決まっていて、runtimeが並べます。
//
//     助動詞 + have + 動詞     can have bought
//
// 書く順番は自由です。.modal(.can).perfect() でも .perfect().modal(.can) でも同じ文になります。

// MARK: - 助動詞

/// 助動詞: can, will, should
///
/// 後ろは原形です。三単現の s も、do も付きません。
///
/// - 正: `She can go.` / `Can she go?` / `She cannot go.`
/// - 誤: `She can goes.` / `Does she can go?`
///
/// 助動詞は数が決まっていて増えないので、自分では足せません。
public struct Modal: Sendable, Hashable {
  let text: String
  /// "can" + "'t". `nil` for "may" and "might", which are hardly ever contracted.
  let contractedNegative: Contracted?
  /// "cannot" is one word.
  let joinsNot: Bool

  struct Contracted: Sendable, Hashable {
    let modal: String
    let not: String
  }

  private init(_ text: String, _ contracted: Contracted?, joinsNot: Bool = false) {
    self.text = text
    self.contractedNegative = contracted
    self.joinsNot = joinsNot
  }

  /// できる、ありうる: It can be stressful.
  public static let can = Modal("can", Contracted(modal: "can", not: "'t"), joinsNot: true)
  /// できた、ありうる
  public static let could = Modal("could", Contracted(modal: "could", not: "n't"))
  /// だろう、するつもりだ
  public static let will = Modal("will", Contracted(modal: "won", not: "'t"))
  /// だろう（控えめ）
  public static let would = Modal("would", Contracted(modal: "would", not: "n't"))
  /// かもしれない、してもよい
  public static let may = Modal("may", nil)
  /// かもしれない（控えめ）
  public static let might = Modal("might", nil)
  /// しなければならない、にちがいない
  public static let must = Modal("must", Contracted(modal: "must", not: "n't"))
  /// したほうがよい、はずだ
  public static let should = Modal("should", Contracted(modal: "should", not: "n't"))
}

/// 助動詞が付いた節。`Base` は、付く前の節です。
///
/// 動詞はもう原形に決まっているので、時制も2つめの助動詞も付きません。
///
/// - 正: `She can go.`
/// - 誤: `She can went.` / `She will can go.` → She will be able to go.
public enum WithModal<Base: Saturation>: Saturation {}

extension WithModal: Sentence where Base: Sentence {}
extension WithModal: Statement where Base: Statement {}
extension WithModal: Incomplete where Base: Incomplete {
  public typealias Missing = Base.Missing
}
extension WithModal: AllowsOmittedPronoun where Base: AllowsOmittedPronoun {}

/// 助動詞を付けられる節。主語があって、助動詞がまだない節です。
///
/// - 正: `She can go.`
/// - 誤: `She will can go.` / `to can go`
public protocol TakesModal: Saturation {}

extension Complete: TakesModal {}
extension Question: TakesModal {}
extension MissingSubject: TakesModal {}
extension MissingObject: TakesModal {}
extension MissingComplement: TakesModal {}

@available(*, unavailable, message: "助動詞は1つの節に1つだけです。will can ではなく will be able to とします")
extension WithModal: TakesModal {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に助動詞は置けません。to can ではなく to be able to とします")
extension Subjectless: TakesModal {}

extension Clause where Saturation: TakesModal {
  /// 助動詞を付けます。動詞は原形になります。
  ///
  /// 時制と同じ場所に入るので、中にある関係代名詞の節には届きません。
  public func modal(_ modal: Modal) -> some Clause<Head, WithModal<Saturation>> {
    EnvironmentClause<Self, WithModal<Saturation>>(content: self) { $0.modal = modal }
  }
}

// MARK: - 完了形

/// 完了形の have の書き方。
public enum HaveStyle: Sendable, Hashable {
  /// you have bought
  case full
  /// you've bought。短くするのは人称代名詞の後ろだけで、ほかは full と同じになります。
  case contracted
}

extension Clause {
  /// 完了形にします。have + 過去分詞です。
  ///
  /// 現在完了は、過去のことを今とつなげて言います。いつのことかを言うときは、過去形にします。
  ///
  /// - 正: `She has bought a gift.` / `She bought a gift yesterday.`
  /// - 誤: `She has bought a gift yesterday.`
  ///
  /// `.tense(.past)` と合わせると過去完了（had bought）に、助動詞と合わせると can have bought になります。
  public func perfect(_ style: HaveStyle = .full) -> some Clause<Head, Saturation> {
    environment { $0.perfect = style }
  }
}
