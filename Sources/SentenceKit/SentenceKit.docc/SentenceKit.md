# ``SentenceKit``

英語の文法を、Swiftの型で読むための目次です。

## Overview

このパッケージでは、文法の規則がprotocolに、単語が型になっています。間違った文は、コンパイルできません。書いた文は、まるごと1つの型になります。

- 規則は、文法書の章立てに合わせて下に並べています。
- 「型」は、その規則を表している型です。Quick Helpで、正しい例と間違った例が読めます。
- 「弾かれる例」は、リポジトリの `Rejected/` にあるファイルです。想定した理由でコンパイルに失敗することを、テストのたびに確かめています。
- 「出典」は、最後の一覧の番号です。

用語は、日本の学校文法に合わせています。文法書によって分け方が違うところは、「分け方が分かれるところ」に書きました。

### 1. 名詞と限定詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 可算名詞の単数は、a / the / my などがないと使えない | ``ArgumentForm``, ``NeedsDeterminer`` | `NounPhrase/SingularNeedsDeterminer` | 1 |
| 前置詞の後ろでも同じ | ``ArgumentForm`` | `NounPhrase/SingularNeedsDeterminerAfterPreposition` | 1 |
| 本来の目的で行く school などは、前置詞の後ろで冠詞が要らない | ``ActivityPlaceNoun`` | | 2 |
| 限定詞は1つだけ | ``UndeterminedForm``, ``Determined`` | `NounPhrase/OneDeterminer` | 3 |
| 代名詞に限定詞は付かない | ``Pronominal`` | `NounPhrase/DeterminerOnPronoun` | |
| 人の名前に限定詞は付けない | ``ProperName`` | `NounPhrase/DeterminerOnName` | |
| someone / something に限定詞は付かない | ``Indefinite`` | `NounPhrase/ArticleOnSomeone` | |
| a は可算名詞の単数だけに付く | ``SingularCountForm`` | `NounPhrase/ArticleOnPlural`, `NounPhrase/ArticleOnUncountable` | 1, 3 |
| every の後ろは単数 | ``SingularCountForm`` | `NounPhrase/EveryOnPlural` | 4 |
| many の後ろは複数形、much の後ろは不可算名詞 | ``PluralCountForm``, ``MassForm`` | `NounPhrase/ManyOnSingular`, `NounPhrase/ManyOnUncountable`, `NounPhrase/MuchOnCountable` | 4 |
| 不可算名詞は複数形にならない | ``PluralizableForm`` | `NounPhrase/PluralOfUncountable` | |
| this は単数、these は複数 | ``TakesThis``, ``TakesThese`` | `NounPhrase/ThisOnPlural`, `NounPhrase/TheseOnSingular` | 3 |

### 2. 形容詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 代名詞に形容詞は付かない | ``TakesAdjective`` | `NounPhrase/AdjectiveOnPronoun` | |
| someone / something の前に形容詞は置けない | ``TakesAdjective``, ``Indefinite`` | `NounPhrase/AdjectiveOnSomeone` | 17 |
| asleep / awake / afraid は、名詞の前に置けない | ``AttributiveAdjective`` | `NounPhrase/PredicateOnlyBeforeNoun` | 5, 6 |

### 3. 動詞と文型

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 自動詞は目的語を取らない（SV） | ``IntransitiveVerb`` | `ClausePattern/ObjectOnIntransitive` | 7 |
| 連結動詞には補語が要る（SVC） | ``LinkingVerb`` | `ClausePattern/MissingComplement` | 8 |
| look / seem の後ろの名詞には like や to be を足す | ``NominalLinkingVerb`` | `ClausePattern/NounAfterLook` | 8 |
| 他動詞には目的語が要る（SVO） | ``TransitiveVerb`` | `ClausePattern/MissingObject` | 7 |
| 目的語を2つ取れるのは授与動詞だけ（SVOO） | ``DitransitiveVerb`` | `ClausePattern/TwoObjects` | 9 |
| give him it ではなく give it to him | ``DirectObjectForm`` | `ClausePattern/PronounAsDirectObject` | 10 |
| 目的語の補語を取れる動詞は決まっている（SVOC） | ``ComplexTransitiveVerb`` | `ClausePattern/ObjectComplement` | 11 |
| 目的語のあとに原形を続けられるのは、知覚動詞と使役動詞だけ | ``TakesBareInfinitive``, ``PerceptionVerb``, ``CausativeVerb`` | `ClausePattern/BareInfinitive` | 18, 19 |
| put には場所も要る | ``PlacementVerb`` | `ClausePattern/MissingPlace` | 11 |
| 人が人であると言うとき、主語と補語の数をそろえる | ``NominalLinkingVerb`` | `ClausePattern/SingularComplementForPlural`, `ClausePattern/PluralComplementForSingular` | |

### 4. 前置詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| listen to のように、相手の前に決まった前置詞が要る動詞がある | ``PrepositionalVerb``, ``TakesObjectWithTo``, ``TakesObjectWithFor``, ``TakesObjectWithAt`` | `Preposition/ListenWithoutTo`, `Preposition/WaitWithTo` | 12 |
| arrive は at か in を取る | ``TakesTo`` | `Preposition/ArriveTo` | 13, 14 |
| 受け手は、間接目的語か to のどちらか1つで表す | ``GiveTypeVerb`` | `ClausePattern/TwoRecipients` | 9 |
| give 型は to、buy 型は for | ``GiveTypeVerb``, ``BuyTypeVerb`` | `Preposition/BuyTo` | 9 |
| discuss に about は要らない | ``TakesAbout`` | `Preposition/DiscussAbout` | 15 |
| go home に to は要らない。home だけで使えるのは移動や到着の動詞 | ``TakesDirectionAdverb``, ``DirectionAdverb`` | `Preposition/HomeWithoutMotion` | 13 |

### 5. 副詞、時制、助動詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 動詞を説明するのは形容詞ではなく副詞 | ``MannerAdverb`` | `Adverb/AdjectiveOnVerb` | |
| hard や well は動詞の前に置かない | ``FinalMannerAdverb`` | `Adverb/HardBeforeVerb` | |
| yesterday は過去形と使う | ``PastTime``, ``PresentTime`` | `Tense/PresentWithYesterday` | |
| 現在完了は、yesterday のような終わった時の語と使わない | ``PresentTime``, ``Have`` | `Tense/PerfectWithYesterday` | 20 |
| 助動詞の後ろは原形で、時制は付かない | ``Modal``, ``AfterModal``, ``TakesTense`` | `Modal/TenseAfterModal` | 21 |
| 助動詞は2つ重ねられない | ``TakesModal`` | `Modal/TwoModals` | 21 |
| to や -ing の中に助動詞は置けない | ``TakesModal`` | `Modal/InsideInfinitive` | 21 |

### 6. 関係代名詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 節の中で、先行詞の場所を空ける | ``Incomplete``, ``Gap`` | `RelativeClause/FilledTwice` | 16 |
| 空いた場所は1つだけ | ``MissingSubject``, ``MissingObject`` | `RelativeClause/UsedTwice` | |
| 省略できるのは、主語以外の関係代名詞 | ``AllowsOmittedPronoun`` | `RelativeClause/OmittedSubject` | 16 |
| who は人、which は物 | ``TakesWho``, ``TakesWhich`` | `RelativeClause/WhoForThing`, `RelativeClause/WhichForPerson` | 16 |
| 空いた場所は、すぐ前の名詞のもの | ``Gap`` | `RelativeClause/WrongGapInNestedClause`, `RelativeClause/WrongGapBetweenThings` | |
| 先行詞にも限定詞が要る | ``ArgumentForm`` | `RelativeClause/BeforeDeterminer` | 1 |

### 7. 疑問文

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 関係代名詞の節は、疑問文の語順にならない | ``Complete`` | `Question/InsideRelativeClause` | |
| 出来上がった疑問文から、あとで場所を空けない | ``Question`` | `Question/GapAfterQuestion` | |
| what や who で尋ねるものは、文から抜ける | ``What``, ``Who`` | `Question/WhatFilledTwice` | |

### 8. 主語のない節（準動詞）

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 主語がなければ、文にならない | ``Subjectless``, ``Sentence`` | `Nonfinite/GerundAlone` | |
| to 不定詞や原形不定詞に、時制は付かない | ``TakesTense`` | `Nonfinite/TenseInInfinitive`, `Nonfinite/TenseInBareInfinitive` | 18, 19 |
| 知覚動詞や使役動詞の補語は、完了形にしない | ``PlainForm``, ``SubjectlessPerfect`` | `Nonfinite/PerfectBareInfinitive` | |
| 準動詞にする動詞に、主語は書かない | ``Nonfinite`` | `Nonfinite/SubjectInGerund` | |
| 動名詞は、主語や目的語、前置詞の目的語になれる | ``Gerund``, ``GerundForm`` | | 22 |
| 目的語を取る動名詞に、冠詞は付かない | ``GerundForm`` | `Nonfinite/ArticleOnGerund` | |
| 目的は to 不定詞で表せる | ``ToInfinitive`` | | 23 |
| 本当の主語を後ろに回すとき、前に置くのは形式主語の it | ``FormalIt``, ``TakesFormalSubject`` | `Nonfinite/RealItAsFormalSubject` | 24 |
| it is … to の … には、行為の評価を表す形容詞が入る。人の気持ちは入らない | ``DescribesAction`` | `Nonfinite/FeelingWithFormalSubject` | 23 |

### 9. 文と文をつなぐ

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| and や but でつなぐ文には、それぞれ主語と動詞がある | ``CompoundSentence``, ``Statement`` | `CompoundSentence/WithoutSubject` | 25 |
| 疑問文は最後に置く | ``Statement``, ``Question`` | `CompoundSentence/QuestionFirst` | |

### runtimeが自動で直すこと

次の規則は間違えようがないので、エラーにはなりません。書いた構造から、正しい形を選びます。

- 三単現の s、過去形、過去分詞、be の形
- do / does / did と、そのあとの原形
- a と an、she と her
- 形容詞の順番（意見、大きさ、新しさ、色）
- always や also の場所（一般動詞の前、be や助動詞の後ろ）
- 助動詞、have、動詞の順番と形（can have bought）
- cannot、can't、won't、you've などの短縮形。短くできない所では短くしない
- 動名詞の主語を単数として扱うこと（Buying gifts **is** …）
- 重文のコンマ
- 句動詞と代名詞の順番（picked it up）

### 型にしていないこと

- **意味:** She put the city on the phone. のような文も、文法が合えば通ります。
- **上書きできるもの:** 時制や否定は、SwiftUIのEnvironmentと同じく何度でも指定できます。内側が勝ちます。時制を付けたあとの助動詞も、内側の時制が勝って消えます。
- **人どうし以外の数:** They are a team. や The problem is my friends. が正しいので、制限していません。
- **まったく同じ名詞句の入れ子:** ``Gap`` が見分けるのは名詞句の型です。`Phone().the()` の節の中に、もう1つ `Phone().the()` の節を入れると、取り違えを見つけられないことがあります。
- **目的語になる動名詞:** enjoy は動名詞、want は to 不定詞、という区別はまだありません。どの他動詞にも動名詞を渡せます。
- **目的の to 不定詞:** I am happy to see you. は、いまは目的の形で書けます。英文は同じですが、木では「何のために」と出ます。
- **自分で足した単語:** 間違った protocol への準拠は防げません。単語の性質は、書く人が決めます。

### 分け方が分かれるところ

- **5文型:** 日本の学校文法に合わせました。be や put の場所を独立させて、SVA と SVOA を足した7文型で分ける文法書もあります（11）。場所が要る動詞は、``PlacementVerb`` として別にしています。
- **限定詞:** 学校文法の冠詞、所有格、指示形容詞、数量の形容詞をまとめています。many を形容詞とする見方もあり、the many books は正しい英語ですが、ここでは書けません（3）。
- **look / seem + 名詞:** 英国の教材には、like なしの形も載っています（8）。広く通じる形だけを通します。
- **give him it:** 実際に使う人もいます（10）。学習用に、give it to him だけを通します。
- **arrive to:** 使われることはありますが、at が標準的です（14）。
- **主語と補語の数:** 多くの場合にそろいますが、明文の規則を確かめられる文献は見つけられませんでした。例外のない「人どうし」だけを規則にしました。
- **不定詞の副詞:** to quietly open のように、to と動詞の間に入れます。避けるべきだとする立場もあります。
- **be + 前置詞句:** 5文型では SV や SVC に入れる立場があります。ここでは必要な前置詞句として ``SVA`` にしています。
- **It is me:** be の補語の代名詞は、目的格にしています。It is I とする立場もあります。

### 出典

規則を確かめるために読んだページです。例文は写していません。出典のない行は、基本的な規則として、文献との照合をしていないものです。

1. [Count nouns, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/count-nouns)
2. [Articles: 'the' or no article, British Council](https://learnenglish.britishcouncil.org/beginner-grammar/articles-2)
3. [English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)
4. [Quantifiers, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/quantifiers)
5. [Adjective order, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/adjective-order)
6. [English adjectives, Wikipedia](https://en.wikipedia.org/wiki/English_adjectives)
7. [Clause structure and verb patterns, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/clause-structure-and-verb-patterns)
8. [Link verbs, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/link-verbs)
9. [Double object verbs, British Council](https://learnenglish.britishcouncil.org/grammar/english-grammar-reference/double-object-verbs)
10. ['Give it me!': pronominal ditransitives in English dialects, English Language & Linguistics](https://cambridge.org/core/journals/english-language-and-linguistics/article/give-it-me-pronominal-ditransitives-in-english-dialects/255096FCBA29EAEFC43DFA003143FA03)（要旨のみ）
11. [English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)
12. [Verbs and prepositions, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/verbs-prepositions)
13. [When Not to Use the Word 'To', VOA Learning English](https://learningenglish.voanews.com/a/when-not-to-use-the-word-to-/5539710.html)
14. ['Arrive At' vs. 'Arrive To', Merriam-Webster](https://www.merriam-webster.com/grammar/arrive-at-vs-arrive-to-usage)
15. [discuss, Merriam-Webster](https://www.merriam-webster.com/dictionary/discuss)
16. [Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)
17. [Indefinite pronouns, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/indefinite-pronouns)（形容詞の位置は、ページ下の質問への回答にあります）
18. [Verbs of Perception, VOA Learning English](https://learningenglish.voanews.com/a/verbs-of-perception-/5099933.html)
19. [The Causative and Sensory Verbs, ESL Grammar The Way You Like It](https://human.libretexts.org/Bookshelves/Languages/English_as_a_Second_Language/ESL_Grammar_The_Way_You_Like_It_(Bissonnette)/05%3A_Book_5/5.07%3A_The_Causative_and_Sensory_Verbs)
20. [Present perfect, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/b1-b2/present-perfect?page=25)（いつのことかを言うときは過去形、と説明しています）
21. [English modal auxiliary verbs, Wikipedia](https://en.wikipedia.org/wiki/English_modal_auxiliary_verbs)（米国南部の might could など、方言には例外があります）
22. ['-ing' forms, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/ing-forms)
23. [Infinitives, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/infinitives?page=1)（it is … to は意見、happy … to は理由、と分けています。it is happy to が誤りだとは書いていません）
24. [Anticipatory It, The Editor's Manual](https://editorsmanual.com/articles/anticipatory-it-sentence-structure/)
25. [Conjunction (grammar), Wikipedia](https://en.wikipedia.org/wiki/Conjunction_(grammar))

語順の規則は、[Where adverbials go in a sentence](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/where-adverbials-go-sentence)、[How often](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/how-often)、[Word order in phrasal verbs](https://learnenglish.britishcouncil.org/grammar/c1-grammar/word-order-phrasal-verbs) で確かめました。also の位置は [Adverbs for Focus](https://www.grammar-quizzes.com/adv_focus.html) で確かめました。

## Topics

### 名詞

- ``NounPhrase``
- ``CountableNoun``
- ``UncountableNoun``
- ``ActivityPlaceNoun``
- ``ThingNoun``
- ``PersonNoun``
- ``Name``
- ``PersonalPronoun``
- ``IndefinitePronoun``
- ``Gerund``

### 名詞にかかるもの

- ``DeterminedNoun``
- ``PluralNoun``
- ``ModifiedNoun``
- ``NounModifier``
- ``Determiner``

### 名詞の性質

- ``NounForm``
- ``NeedsDeterminer``
- ``BarePlural``
- ``Uncountable``
- ``Determined``
- ``Pronominal``
- ``ProperName``
- ``Indefinite``
- ``GerundForm``
- ``GrammaticalNumber``
- ``Singular``
- ``Plural``
- ``ReferentKind``
- ``Person``
- ``Thing``

### 名詞に付けられるもの

- ``ArgumentForm``
- ``DirectObjectForm``
- ``UndeterminedForm``
- ``SingularCountForm``
- ``PluralCountForm``
- ``MassForm``
- ``PluralizableForm``
- ``TakesThis``
- ``TakesThese``
- ``DescribableForm``
- ``TakesAdjective``

### 形容詞

- ``Adjective``
- ``AttributiveAdjective``
- ``DescribesAction``
- ``AdjectiveCategory``

### 動詞の分類

- ``Verb``
- ``IntransitiveVerb``
- ``LinkingVerb``
- ``NominalLinkingVerb``
- ``TransitiveVerb``
- ``DitransitiveVerb``
- ``ComplexTransitiveVerb``
- ``TakesBareInfinitive``
- ``PerceptionVerb``
- ``CausativeVerb``
- ``TakesFormalSubject``
- ``PlacementVerb``

### 動詞と前置詞

- ``PrepositionalVerb``
- ``TakesObjectWithTo``
- ``TakesObjectWithFor``
- ``TakesObjectWithAt``
- ``GiveTypeVerb``
- ``BuyTypeVerb``
- ``MotionVerb``
- ``TakesTo``
- ``TakesDirectionAdverb``
- ``TakesAbout``

### 文型

- ``SentencePattern``
- ``SV``
- ``SVA``
- ``SVC``
- ``FormalSVC``
- ``SVO``
- ``SVOA``
- ``SVOO``
- ``SVOC``

### 文型の中に入るもの

- ``RequiredPhrase``
- ``Place``
- ``Argument``
- ``Gap``
- ``Antecedent``
- ``Unspoken``
- ``FormalIt``
- ``Complement``
- ``NounComplement``
- ``BareInfinitive``

### 節

- ``Clause``
- ``VerbClause``
- ``ModifiedClause``
- ``ClauseModifier``
- ``Saturation``
- ``Sentence``
- ``Statement``
- ``Complete``
- ``Question``
- ``Subjectless``
- ``SubjectlessPerfect``
- ``HasSubject``
- ``PlainForm``
- ``Nonfinite``
- ``Incomplete``
- ``AfterModal``

### 時制、完了形、否定

- ``Tense``
- ``Present``
- ``Past``
- ``TimeExpression``
- ``PresentTime``
- ``PastTime``
- ``NoTime``
- ``TakesTense``
- ``Have``
- ``PerfectSubjectlessClause``
- ``ContractedHave``
- ``Not``
- ``ContractedNot``
- ``Contraction``

### 助動詞

- ``Modal``
- ``ModalClause``
- ``TakesModal``

### 副詞

- ``Adverb``
- ``MannerAdverb``
- ``FinalMannerAdverb``
- ``FrequencyAdverb``
- ``FocusAdverb``
- ``PlaceAdverb``
- ``DirectionAdverb``
- ``AtEnd``
- ``BeforeVerb``
- ``SentenceEnd``
- ``ToInfinitive``

### 前置詞句

- ``PrepositionalPhrase``
- ``PlacePhrase``
- ``On``
- ``In``
- ``At``
- ``To``
- ``From``
- ``With``
- ``For``
- ``About``
- ``StrandedClause``

### 関係代名詞と疑問文

- ``RelativeClause``
- ``RelativePronoun``
- ``RelativeThat``
- ``RelativeWho``
- ``RelativeWhich``
- ``OmittedPronoun``
- ``MissingSubject``
- ``MissingObject``
- ``MissingComplement``
- ``AllowsOmittedPronoun``
- ``TakesWho``
- ``TakesWhich``
- ``YesNoQuestion``
- ``What``
- ``Who``

### 重文

- ``CompoundSentence``
- ``SentencePart``
- ``Conjunction``

### 単語の形

- ``Word``
- ``CountableForms``
- ``PronounForms``
- ``AdjectiveForm``
- ``VerbForms``
- ``InitialSound``

### 出力

- ``Rendering``
- ``Token``
- ``SyntaxNode``
- ``Role``
