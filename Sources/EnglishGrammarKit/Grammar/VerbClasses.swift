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
/// // drink coffee
/// Drink {
///   Coffee()
/// }
/// ```
///
/// 用語: verb（動詞）。品詞の名前です。
///
/// 出典: [Clause structure and verb patterns, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/clause-structure-and-verb-patterns)
public protocol Verb: Word {
  /// 動詞の活用。
  static var forms: VerbForms { get }
}

// MARK: - 5文型

/// 自動詞（第1文型 SV）。目的語を取りません。
///
/// - 正: `She sleeps.`
/// - 誤: `She sleeps the bed.` → 目的語は取れない
///
/// 辞書のラベル: `[I]`。[Cambridge Learner's Dictionary の前付け](https://assets.cambridge.org/97805216/81964/frontmatter/9780521681964_frontmatter.pdf)にあります（<doc:DictionaryLabels>）。
///
/// 用語: intransitive verb（自動詞、完全自動詞）。文法の用語です。
///
/// 出典: [Transitive verb, Wikipedia](https://en.wikipedia.org/wiki/Transitive_verb)、[川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)
public protocol IntransitiveVerb: Verb {}

/// 連結動詞（第2文型 SVC）。主語と補語をつなぎます。不完全自動詞とも呼びます。
///
/// - 正: `She looks happy.`
/// - 誤: `She looks.` → 補語がない
///
/// 辞書のラベル: `[L only + adjective]`。``NominalLinkingVerb`` ではない look や seem のラベルです。出典は未確認です（<doc:DictionaryLabels>）。
///
/// 用語: linking verb、copular verb（連結動詞）。文法の用語です。学校文法では不完全自動詞と呼びます。
///
/// 出典: [Copula (linguistics), Wikipedia](https://en.wikipedia.org/wiki/Copula_(linguistics))、[川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)
public protocol LinkingVerb: Verb {}

/// 名詞も補語にできる連結動詞: be, become
///
/// look と seem の後ろの名詞には、ふつう like や to be を足します。
/// 英国では省くこともありますが、ここでは通しません。
///
/// - 正: `She became a teacher.`
/// - 誤: `She looks a teacher.` → look like a teacher
///
/// 辞書のラベル: `[L]`。出典は未確認です（<doc:DictionaryLabels>）。
///
/// 用語: このパッケージの名前です。連結動詞（linking verb）のうち、後ろに置けるものが広いものです。
///
/// 出典: [Link verbs, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/link-verbs)
public protocol NominalLinkingVerb: LinkingVerb {}

/// 他動詞（第3文型 SVO）。目的語が必要です。
///
/// - 正: `She likes music.`
/// - 誤: `She likes.` → 目的語がない
///
/// 辞書のラベル: `[T]`。[Cambridge Learner's Dictionary の前付け](https://assets.cambridge.org/97805216/81964/frontmatter/9780521681964_frontmatter.pdf)にあります（<doc:DictionaryLabels>）。
///
/// 用語: transitive verb（他動詞、完全他動詞）。文法の用語です。
///
/// 出典: [Transitive verb, Wikipedia](https://en.wikipedia.org/wiki/Transitive_verb)、[川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)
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
///
/// 辞書のラベル: `[+ -ing]`。出典は未確認です（<doc:DictionaryLabels>）。
///
/// 用語: このパッケージの名前です。後ろに動名詞と to 不定詞のどちらを取るか、という規則を名前にしました。
///
/// 出典: [Verbs followed by '-ing' or infinitive, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/a1-a2/verbs-followed-ing-or-infinitive)
public protocol TakesGerund: TransitiveVerb {}

/// to 不定詞を目的語に取れる動詞: want, help, like, get
///
/// get to do は「〜する機会がある」という意味です。後ろが動名詞の get to doing とは、to の種類が違います（<doc:Verbals>）。
///
/// - 正: `She wants to buy a gift.`
/// - 誤: `She wants buying a gift.`
///
/// 辞書のラベル: `[+ to infinitive]`。出典は未確認です（<doc:DictionaryLabels>）。
///
/// 用語: このパッケージの名前です。後ろに動名詞と to 不定詞のどちらを取るか、という規則を名前にしました。
///
/// 出典: [Verbs followed by '-ing' or infinitive, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/a1-a2/verbs-followed-ing-or-infinitive)、[get, Oxford Learner's Dictionaries](https://www.oxfordlearnersdictionaries.com/definition/english/get)
public protocol TakesToInfinitive: TransitiveVerb {}

/// 動詞の原形を、すぐ後ろに続けられる動詞: help
///
/// to 不定詞から to が落ちた形です。to があっても、意味はほぼ同じです。このように使える動詞は、help のほかにほとんどありません。
///
/// 目的語のあとに原形を続ける形（help him carry it）は、``TakesBareInfinitive`` です。help は両方に準拠します。
///
/// - 正: `She helped carry the box.` / `She helped to carry the box.`
/// - 誤: `She wanted carry the box.` → want の後ろは to 不定詞
///
/// 辞書のラベル: `[+ infinitive without to]`。出典は未確認です（<doc:DictionaryLabels>）。
///
/// 用語: このパッケージの名前です。原形不定詞（bare infinitive）が、to 不定詞と同じ目的語の場所に来ることを表します。
///
/// 出典: [McEnery & Xiao (2005)](https://www.lancaster.ac.uk/fass/projects/corpus/ZJU/xpapers/Xiao_help.pdf)
public protocol TakesBareInfinitiveObject: TakesToInfinitive {}

/// 疑問文を、文の中に入れて続けられる動詞: know, wonder, ask
///
/// 物を目的語に取れるかどうかとは、別の性質です。
///
/// | | 物 | 疑問文 |
/// |---|---|---|
/// | know | ○ know the man | ○ know what she bought |
/// | wonder | × | ○ wonder what she bought |
/// | like | ○ like the phone | × |
///
/// ask のように相手も取れる動詞（``DitransitiveVerb``）なら、相手と疑問文を並べられます。
///
/// - 正: `I know what she bought.` / `She asked him whether he can come.`
/// - 誤: `I wonder the phone.` → wonder の後ろに来るのは、物ではなく問い
///
/// 辞書のラベル: `[+ question word]`。[Cambridge Learner's Dictionary の前付け](https://assets.cambridge.org/97805216/81964/frontmatter/9780521681964_frontmatter.pdf)にあります。相手も取る ask の形は `[+ obj + question word]` で、こちらの出典は未確認です（<doc:DictionaryLabels>）。
///
/// 用語: このパッケージの名前です。間接疑問文（indirect question）を取ることを表します。疑問文の部分を目的語と見て、wonder のこの使い方を他動詞に分ける辞書もあります。
///
/// 出典: [Embedded content questions, Essentials of Linguistics](https://ecampusontario.pressbooks.pub/essentialsoflinguistics2/chapter/embedded-content-questions/)、[Reporting verbs, EF](https://www.ef.com/ca/english-resources/english-grammar/reporting-verbs/)、[wonder, Merriam-Webster](https://www.merriam-webster.com/dictionary/wondering)
public protocol TakesQuestion: Verb {}

/// 授与動詞（第4文型 SVOO）。間接目的語と直接目的語を取れます。
///
/// 第3文型にも書き換えられ、そのときの前置詞で ``GiveTypeVerb`` と ``BuyTypeVerb`` に分かれます。
///
/// - 正: `She gave him a book.`
/// - 誤: `She used him a book.` → use は授与動詞ではない
///
/// 辞書のラベル: `[+ two objects]`。[Cambridge Learner's Dictionary の前付け](https://assets.cambridge.org/97805216/81964/frontmatter/9780521681964_frontmatter.pdf)にあります（<doc:DictionaryLabels>）。
///
/// 用語: ditransitive verb（授与動詞、二重目的語動詞）。文法の用語です。
///
/// 出典: [Ditransitive verb, Wikipedia](https://en.wikipedia.org/wiki/Ditransitive_verb)、[川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)
public protocol DitransitiveVerb: TransitiveVerb where _TakesTwoObjects == _Yes {}

/// 目的語と、目的語を説明する補語を取れる動詞（第5文型 SVOC）。不完全他動詞とも呼びます。
///
/// 補語は目的語を説明します。him = happy の関係です。
///
/// - 正: `She made him happy.`
/// - 誤: `She used him happy.` → use は補語を取れない
///
/// 辞書のラベル: `[+ obj + noun or adjective]`。出典は未確認です（<doc:DictionaryLabels>）。
///
/// 用語: complex transitive verb（不完全他動詞）。文法の用語です。
///
/// 出典: [English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)、[川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)
public protocol ComplexTransitiveVerb: TransitiveVerb where _TakesNounComplement == _Yes {}

/// 目的語のあとに、動詞の原形を続けられる動詞（第5文型 SVOC の一種）。
///
/// 目的語が、後ろの動詞の意味上の主語になります。him = go の人です。to は付きません。help だけは、to を付けた help him to go も正しい英語ですが、まだ書けません。
///
/// - 正: `She saw him go.` / `She made him go.` / `She helped him go.`
/// - 誤: `She saw him to go.` / `She used him go.`
///
/// 辞書のラベル: `[+ obj + infinitive without to]`。出典は未確認です（<doc:DictionaryLabels>）。
///
/// 用語: このパッケージの名前です。原形不定詞（bare infinitive）を取ることを表します。
///
/// 出典: [Verbs of Perception, VOA Learning English](https://learningenglish.voanews.com/a/verbs-of-perception-/5099933.html)、[The Causative and Sensory Verbs, ESL Grammar The Way You Like It](https://human.libretexts.org/Bookshelves/Languages/English_as_a_Second_Language/ESL_Grammar_The_Way_You_Like_It_(Bissonnette)/05%3A_Book_5/5.07%3A_The_Causative_and_Sensory_Verbs)
public protocol TakesBareInfinitive: TransitiveVerb {}

/// 知覚動詞: see, watch
///
/// - 正: `She watched him open the box.`（開けるところを終わりまで見た）
///
/// 用語: verb of perception（知覚動詞）。文法の用語です。
///
/// 出典: [Verbs of Perception, VOA Learning English](https://learningenglish.voanews.com/a/verbs-of-perception-/5099933.html)、[村岡宗一郎「英語における使役動詞と知覚動詞の補文における不定詞の選択制限に関する通時的・共時的研究」（要旨）](https://nihon-u.repo.nii.ac.jp/record/2002100/files/Muraoka-Soichiro-1.pdf)
public protocol PerceptionVerb: TakesBareInfinitive {}

/// 使役動詞: make
///
/// - 正: `She made him open the box.`（開けさせた）
///
/// 用語: causative verb（使役動詞）。文法の用語です。
///
/// 出典: [Causative, Wikipedia](https://en.wikipedia.org/wiki/Causative)、[村岡宗一郎「英語における使役動詞と知覚動詞の補文における不定詞の選択制限に関する通時的・共時的研究」（要旨）](https://nihon-u.repo.nii.ac.jp/record/2002100/files/Muraoka-Soichiro-1.pdf)
public protocol CausativeVerb: TakesBareInfinitive {}

/// 形式主語の it を取れる連結動詞: be, seem, become
///
/// - 正: `It is great to watch movies.` / `It seems good to wait.`
///
/// 用語: このパッケージの名前です。連結動詞（linking verb）のうち、後ろに置けるものが広いものです。
///
/// 出典: [Link verbs, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/link-verbs)
public protocol TakesFormalSubject: LinkingVerb {}

// MARK: - 前置詞との相性

/// give 型の授与動詞。第3文型にすると、受け手は to で表します。
///
/// 受け手は1人だけなので、2つの形のどちらかを選びます。
///
/// - 正: `She gave him a book.` = `She gave a book to him.`
/// - 誤: `She gave him a book to her.` → 受け手が2人いる
///
/// 用語: このパッケージの名前です。受け手を to で表すか、for で表すかの分類です。2つの形の交替は dative shift（与格交替）と呼びます。
///
/// 出典: [Double object verbs, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/double-object-verbs)、[Dative shift, Wikipedia](https://en.wikipedia.org/wiki/Dative_shift)
public protocol GiveTypeVerb: DitransitiveVerb {}

/// buy 型の授与動詞。第3文型にすると、受け手は for で表します。
///
/// - 正: `She bought him a book.` = `She bought a book for him.`
/// - 誤: `She bought a book to him.`
///
/// 用語: このパッケージの名前です。受け手を to で表すか、for で表すかの分類です。2つの形の交替は dative shift（与格交替）と呼びます。
///
/// 出典: [Double object verbs, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/double-object-verbs)、[Dative shift, Wikipedia](https://en.wikipedia.org/wiki/Dative_shift)
public protocol BuyTypeVerb: DitransitiveVerb {}

/// 移動の動詞。行き先を to や home で表せます。
///
/// - 正: `She went to school.` / `She went home.`
/// - 誤: `She studied home.` → studied at home
///
/// 用語: motion verb（移動動詞）。よく使われる名前ですが、出典は未確認です。to home と言わない規則だけ、確かめています。
///
/// 出典: [When Not to Use the Word 'To', VOA Learning English](https://learningenglish.voanews.com/a/when-not-to-use-the-word-to-/5539710.html)
public protocol MotionVerb: IntransitiveVerb, TakesTo, TakesDirectionAdverb {}

/// home のような、行き先を表す副詞を取れる動詞。
///
/// arrive は to を取りませんが、home は取れます。
///
/// - 正: `She went home.` / `She arrived home.`
/// - 誤: `She studied home.` → studied at home
///
/// 用語: このパッケージの名前です。go home に to が要らない、という規則をもとにしています。
///
/// 出典: [When Not to Use the Word 'To', VOA Learning English](https://learningenglish.voanews.com/a/when-not-to-use-the-word-to-/5539710.html)
public protocol TakesDirectionAdverb: Verb {}

/// 行き先や話し相手を to で表せる動詞。
///
/// - 正: `She went to the city.` / `She talked to him.`
/// - 誤: `She arrived to the city.` → arrived in the city
///
/// 用語: このパッケージの名前です。動詞の後ろの前置詞の規則を、名前にしました。
///
/// 出典: [Verbs and prepositions, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/verbs-prepositions)
public protocol TakesTo: Verb {}

/// 話題を about で表せる動詞。
///
/// - 正: `She talked about the movie.`
/// - 誤: `She discussed about the movie.` → discuss は他動詞
///
/// 用語: このパッケージの名前です。動詞の後ろの前置詞の規則を、名前にしました。
///
/// 出典: [Verbs and prepositions, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/verbs-prepositions)
public protocol TakesAbout: Verb {}

/// 決まった前置詞で相手を表せる動詞: listen to, wait for, look at, write to
///
/// 日本語の「〜を」につられて、前置詞を忘れやすい動詞です。
///
/// - 正: `She listens to music.`
/// - 誤: `She listens music.`
///
/// 用語: prepositional verb（前置詞付き動詞）。文法の用語です。
///
/// 出典: [English phrasal verbs, Wikipedia](https://en.wikipedia.org/wiki/English_phrasal_verbs)
public protocol PrepositionalVerb: Verb {}

/// to で相手を表す動詞: listen to, write to, get to, look forward to
///
/// この to は前置詞なので、後ろに動詞を続けるときは動名詞にします: look forward to seeing
///
/// 用語: このパッケージの名前です。前置詞付き動詞（prepositional verb）を、前置詞で分けたものです。
///
/// 出典: [Verbs and prepositions, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/verbs-prepositions)
public protocol TakesObjectWithTo: PrepositionalVerb {}
/// for で相手を表す動詞: wait for
///
/// 用語: このパッケージの名前です。前置詞付き動詞（prepositional verb）を、前置詞で分けたものです。
///
/// 出典: [Verbs and prepositions, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/verbs-prepositions)
public protocol TakesObjectWithFor: PrepositionalVerb {}
/// at で相手を表す動詞: look at
///
/// 用語: このパッケージの名前です。前置詞付き動詞（prepositional verb）を、前置詞で分けたものです。
///
/// 出典: [Verbs and prepositions, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/verbs-prepositions)
public protocol TakesObjectWithAt: PrepositionalVerb {}

/// 目的語のほかに、場所も必要な動詞（SVOA）。
///
/// - 正: `She put the phone on the table.`
/// - 誤: `She put the phone.` → どこに、がない
///
/// 用語: このパッケージの名前です。外せない場所の語句（obligatory adverbial）を取る動詞です。
///
/// 出典: [English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)、[Adverbial, Wikipedia](https://en.wikipedia.org/wiki/Adverbial)
public protocol PlacementVerb: Verb {}
