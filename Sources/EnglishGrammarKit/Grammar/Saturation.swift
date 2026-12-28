// 節や動詞句に、必要なものがそろっているか。
//
// 状態は型で、状態ごとにできることは protocol で表します。

/// 節や動詞句に、必要なものがそろっているか。
///
/// | 状態 | 例 | 何か |
/// |---|---|---|
/// | ``Complete`` | he left the phone | 独立節。文になれる |
/// | ``Question`` | did he leave the phone | 独立節。文になれる |
/// | ``MissingSubject`` | ▢ left the phone | 節。関係代名詞の節の中身 |
/// | ``MissingObject`` | he left ▢ | 節。関係代名詞の節の中身 |
/// | ``Subordinate`` | that he left | 従属節 |
/// | ``Subjectless`` | leave the phone | 動詞句 |
///
/// 時制か助動詞を付けると、``Finite`` が外側に付きます。
public protocol Saturation: Sendable {
  /// What `perfect()` makes of this state.
  associatedtype _Perfect: Saturation = Self
}

// MARK: - 節

/// 主語のある状態。これなら節（``Clause``）です。
///
/// 空いた場所が主語でも、主語の場所はあるので節です: ▢ left
public protocol HasSubject: Saturation {}

/// 独立できる状態。それだけで文（``Sentence``）になれます。
///
/// - 正: `He left.`
/// - 誤: `that he left` / `buying gifts`
public protocol Independent: HasSubject {}

/// 平叙文になれる状態。疑問文にしたり、and や but でほかの文につないだりできます。
///
/// - 正: `She is busy, but he can come.`
/// - 誤: `Is she busy, but he can come.`
public protocol Statement: Independent {}

/// すべてそろった節。
///
/// - 正: `He left the phone.`
public enum Complete: Statement {}

/// 疑問文になった節。もう出来上がっているので、あとから場所を空けたり、もう一度疑問文にしたりはできません。
///
/// - 正: `Does she talk about the movie?`
/// - 誤: `What does she talk about?` を、Yes / No の疑問文から作る
public enum Question<Base: HasSubject>: Independent {}

/// Questions, also with a tense or a modal around them. The unavailable overloads use it.
public protocol _QuestionState: Independent {}
extension Question: _QuestionState {}
extension Finite: _QuestionState where Base: _QuestionState {}

/// 従属節になった状態。もう中身は変えられません: that he left
public enum Subordinate: HasSubject {}

/// 定形。時制か助動詞が決まった状態です。
///
/// 1つの節で時制を持てるのは、動詞のまとまりの先頭の1語だけです。だから、時制か助動詞のどちらかを、1回だけ付けられます。
/// 付けなければ、現在形になります。
///
/// - 正: `She went.` / `She can go.`
/// - 誤: `She can went.` / `She will can go.`
public enum Finite<Base: Saturation>: Saturation {}

extension Finite: HasSubject where Base: HasSubject {}
extension Finite: Independent where Base: Independent {}
extension Finite: Statement where Base: Statement {}

// MARK: - 動詞句

/// 主語のない状態。動詞句です。動名詞や不定詞になって、ほかの文の部品になります。
///
/// 時制も助動詞も付きません。主語を書かずに `init` を呼ぶと、この状態になります。
///
/// - 正: `Buying gifts is stressful.` ← `Gerund(Buy(object: Gift().plural()))`
/// - 誤: `Buying gifts.` → 主語と、時制のある動詞がない
public enum Subjectless: Saturation {
  public typealias _Perfect = SubjectlessPerfect
}

/// 動詞句を完了形にした状態: having seen, to have seen
///
/// 動名詞と to 不定詞にはなれますが、知覚動詞や使役動詞の補語にはなれません。
///
/// - 正: `Having seen her is great.`
/// - 誤: `She watched him have opened it.`
public enum SubjectlessPerfect: Saturation {}

/// 動詞句の状態。準動詞（``VerbalPhrase``）にできます。
///
/// - 正: `buying gifts` / `to have seen her`
/// - 誤: `she buying gifts` → 主語を書いている
public protocol Nonfinite: Saturation {}

extension Subjectless: Nonfinite {}
extension SubjectlessPerfect: Nonfinite {}

@available(*, unavailable, message: "to 不定詞や動名詞、原形不定詞にする動詞に、主語は書きません。subject: を外します")
extension Complete: Nonfinite {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に、時制や助動詞は置けません。to can ではなく to be able to とします")
extension Finite: Nonfinite {}

/// 動詞の原形だけの状態。知覚動詞や使役動詞の補語になれます。
///
/// - 正: `She watched him open it.`
/// - 誤: `She watched him have opened it.`
public protocol PlainForm: Nonfinite {}

extension Subjectless: PlainForm {}

@available(*, unavailable, message: "知覚動詞や使役動詞の補語は、完了形にしません: watch him open it")
extension SubjectlessPerfect: PlainForm {}

@available(*, unavailable, message: "to 不定詞や動名詞、原形不定詞にする動詞に、主語は書きません。subject: を外します")
extension Complete: PlainForm {}

@available(*, unavailable, message: "to 不定詞や動名詞の中に、時制や助動詞は置けません。to can ではなく to be able to とします")
extension Finite: PlainForm {}

// MARK: - 1か所が空いた状態

/// 1か所が空いた節。関係代名詞や疑問詞が、空いた場所の代わりをします。
///
/// - 正: the phone that `he left ▢`
/// - 誤: the phone that `he left it` → 空いた場所がない
public protocol Incomplete: HasSubject {
  /// 空いた場所に入るはずのもの。関係代名詞の節では、説明されている名詞句（先行詞）です。
  associatedtype Missing: Antecedent
}

/// 1か所が空いた、to 不定詞の中身。名詞にかかる to 不定詞になります。
///
/// 空いた場所が目的語なら「〜するための」、主語なら「〜してくれる」にあたります。
///
/// - 正: a book to `read ▢` / a friend to `▢ help me`
/// - 誤: a book to `read it` → 空いた場所がない
public protocol IncompleteInfinitive: Saturation {
  associatedtype Missing: Antecedent
}

/// 主語が空いた節: the man who `▢ left`
public enum MissingSubject<Missing: Antecedent>: Incomplete, IncompleteInfinitive {}

/// 動詞の目的語が空いた節: the phone that `he left ▢`
public enum MissingObject<Missing: Antecedent>: Incomplete {}

/// 補語が空いた節: what `it is ▢`
public enum MissingComplement<Missing: Antecedent>: Incomplete {}

/// 目的語が空いた動詞句: a book to `read ▢`
public enum SubjectlessMissingObject<Missing: Antecedent>: IncompleteInfinitive {}

/// 前置詞の目的語が空いた状態: the table that `he left the phone on ▢`, music to `listen to ▢`
///
/// `Base` は、空く前の状態です。
public enum MissingPrepositionObject<Base: Saturation, Missing: Antecedent>: Saturation {}

extension MissingPrepositionObject: HasSubject, Incomplete where Base: HasSubject {}
extension MissingPrepositionObject: IncompleteInfinitive where Base: Nonfinite {}

extension Finite: Incomplete where Base: Incomplete {
  public typealias Missing = Base.Missing
}

/// 前置詞の目的語を空けられる状態。まだどこも空いていない節か動詞句です。
///
/// - 正: the table that `he left the phone on ▢`
/// - 誤: 疑問文にしてから空ける
public protocol CanStrandPreposition: Saturation {}

extension Complete: CanStrandPreposition {}
extension Subjectless: CanStrandPreposition {}
extension SubjectlessPerfect: CanStrandPreposition {}
extension Finite: CanStrandPreposition where Base: CanStrandPreposition {}
