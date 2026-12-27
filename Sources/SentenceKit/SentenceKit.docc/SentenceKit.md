# ``SentenceKit``

英語の文法を、Swiftの型で読むための目次です。

## Overview

このパッケージでは、文法の規則がprotocolに、単語の性質が型や準拠になっています。間違った文は、コンパイルできません。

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
| a は可算名詞の単数だけに付く | ``SingularCountForm`` | `NounPhrase/ArticleOnPlural`, `NounPhrase/ArticleOnUncountable` | 1, 3 |
| every の後ろは単数 | ``SingularCountForm`` | `NounPhrase/EveryOnPlural` | 4 |
| many の後ろは複数形、much の後ろは不可算名詞 | ``PluralCountForm``, ``MassForm`` | `NounPhrase/ManyOnSingular`, `NounPhrase/ManyOnUncountable`, `NounPhrase/MuchOnCountable` | 4 |
| 不可算名詞は複数形にならない | ``PluralizableForm`` | `NounPhrase/PluralOfUncountable` | |
| this は単数、these は複数 | ``TakesThis``, ``TakesThese`` | `NounPhrase/ThisOnPlural`, `NounPhrase/TheseOnSingular` | 3 |

### 2. 形容詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 代名詞に形容詞は付かない | ``DescribableForm`` | `NounPhrase/AdjectiveOnPronoun` | |
| asleep / awake / afraid は、名詞の前に置けない | ``PredicateOnly``, ``AnyPosition`` | `NounPhrase/PredicateOnlyBeforeNoun` | 5, 6 |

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
| put には場所も要る | ``PlacementVerb`` | `ClausePattern/MissingPlace` | 11 |
| 人が人であると言うとき、主語と補語の数をそろえる | ``NominalLinkingVerb`` | `ClausePattern/SingularComplementForPlural`, `ClausePattern/PluralComplementForSingular` | |

### 4. 前置詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| listen to のように、相手の前に決まった前置詞が要る動詞がある | ``PrepositionalVerb`` | `Preposition/ListenWithoutTo`, `Preposition/WaitWithTo` | 12 |
| arrive は at か in を取る | ``TakesTo`` | `Preposition/ArriveTo` | 13, 14 |
| 受け手は、間接目的語か to のどちらか1つで表す | ``GiveTypeVerb`` | `ClausePattern/TwoRecipients` | 9 |
| give 型は to、buy 型は for | ``GiveTypeVerb``, ``BuyTypeVerb`` | `Preposition/BuyTo` | 9 |
| discuss に about は要らない | ``TakesAbout`` | `Preposition/DiscussAbout` | 15 |
| go home に to は要らない。home だけで使えるのは移動や到着の動詞 | ``TakesDirectionAdverb``, ``DirectionAdverb`` | `Preposition/HomeWithoutMotion` | 13 |

### 5. 副詞と時制

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 動詞を説明するのは形容詞ではなく副詞 | ``MannerAdverb`` | `Adverb/AdjectiveOnVerb` | |
| hard や well は動詞の前に置かない | ``FinalMannerAdverb`` | `Adverb/HardBeforeVerb` | |
| yesterday は過去形と使う | ``PastTime``, ``PresentTime`` | `Tense/PresentWithYesterday` | |

### 6. 関係代名詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 節の中で、先行詞の場所を空ける | ``Incomplete``, ``Gap`` | `RelativeClause/FilledTwice` | 16 |
| 空いた場所は1つだけ | ``MissingSubject``, ``MissingObject`` | `RelativeClause/UsedTwice` | |
| 省略できるのは、主語以外の関係代名詞 | ``AllowsOmittedPronoun`` | `RelativeClause/OmittedSubject` | 16 |
| who は人、which は物 | ``TakesWho``, ``TakesWhich`` | `RelativeClause/WhoForThing`, `RelativeClause/WhichForPerson` | 16 |
| 空いた場所は、すぐ前の名詞のもの | ``Gap`` | `RelativeClause/WrongGapInNestedClause` | |
| 先行詞にも限定詞が要る | ``ArgumentForm`` | `RelativeClause/BeforeDeterminer` | 1 |

### 7. 疑問文

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 関係代名詞の節は、疑問文の語順にならない | ``Complete`` | `Question/InsideRelativeClause` | |
| 出来上がった疑問文から、あとで場所を空けない | ``Question`` | `Question/GapAfterQuestion` | |
| what や who で尋ねるものは、文から抜ける | ``What``, ``Who`` | `Question/WhatFilledTwice` | |

### runtimeが自動で直すこと

次の規則は間違えようがないので、エラーにはなりません。書いた構造から、正しい形を選びます。

- 三単現の s、過去形、be の形
- do / does / did と、そのあとの原形
- a と an、she と her
- 形容詞の順番（意見、大きさ、新しさ、色）
- always などの場所（一般動詞の前、be の後ろ）
- 句動詞と代名詞の順番（picked it up）

### 型にしていないこと

- **意味:** She put the city on the phone. のような文も、文法が合えば通ります。
- **上書きできるもの:** 時制や否定は、SwiftUIのEnvironmentと同じく何度でも指定できます。内側が勝ちます。
- **人どうし以外の数:** They are a team. や The problem is my friends. が正しいので、制限していません。
- **同じ種類の名詞句の入れ子:** ``Gap`` が見分けるのは名詞句の型です。`phone.the()` と `table.the()` は同じ型なので、入れ子にして取り違えても、外側でも使っていれば通ります。
- **自分で足した単語:** `PresentTime("yesterday")` や、間違った protocol への準拠は防げません。単語の性質は、書く人が決めます。

### 分け方が分かれるところ

- **5文型:** 日本の学校文法に合わせました。be や put の場所を独立させて、SVA と SVOA を足した7文型で分ける文法書もあります（11）。場所が要る動詞は、``PlacementVerb`` として別にしています。
- **限定詞:** 学校文法の冠詞、所有格、指示形容詞、数量の形容詞をまとめています。many を形容詞とする見方もあり、the many books は正しい英語ですが、ここでは書けません（3）。
- **look / seem + 名詞:** 英国の教材には、like なしの形も載っています（8）。広く通じる形だけを通します。
- **give him it:** 実際に使う人もいます（10）。学習用に、give it to him だけを通します。
- **arrive to:** 使われることはありますが、at が標準的です（14）。
- **主語と補語の数:** 多くの場合にそろいますが、明文の規則を確かめられる文献は見つけられませんでした。例外のない「人どうし」だけを規則にしました。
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

語順の規則は、[Where adverbials go in a sentence](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/where-adverbials-go-sentence)、[How often](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/how-often)、[Word order in phrasal verbs](https://learnenglish.britishcouncil.org/grammar/c1-grammar/word-order-phrasal-verbs) で確かめました。

## Topics

### 名詞

- ``NounPhrase``
- ``CountableNoun``
- ``UncountableNoun``
- ``ActivityPlaceNoun``
- ``Name``
- ``Pronoun``

### 名詞の性質

- ``NounForm``
- ``NeedsDeterminer``
- ``BarePlural``
- ``Uncountable``
- ``Determined``
- ``Pronominal``
- ``ProperName``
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

### 形容詞

- ``Adjective``
- ``AdjectivePosition``
- ``AnyPosition``
- ``PredicateOnly``
- ``AdjectiveCategory``

### 動詞の分類

- ``Verb``
- ``VerbForms``
- ``IntransitiveVerb``
- ``LinkingVerb``
- ``NominalLinkingVerb``
- ``TransitiveVerb``
- ``DitransitiveVerb``
- ``ComplexTransitiveVerb``
- ``PlacementVerb``

### 動詞と前置詞

- ``PrepositionalVerb``
- ``GiveTypeVerb``
- ``BuyTypeVerb``
- ``MotionVerb``
- ``TakesTo``
- ``TakesDirectionAdverb``
- ``TakesAbout``
- ``VerbPreposition``
- ``PlacePhrase``

### 節

- ``Clause``
- ``VerbClause``
- ``Saturation``
- ``Sentence``
- ``Complete``
- ``Question``
- ``Incomplete``

### 時制と否定

- ``Tense``
- ``PresentTime``
- ``PastTime``
- ``NegationStyle``

### 副詞

- ``MannerAdverb``
- ``FinalMannerAdverb``
- ``FrequencyAdverb``
- ``PlaceAdverb``
- ``DirectionAdverb``

### 関係代名詞と疑問詞

- ``Gap``
- ``Antecedent``
- ``MissingSubject``
- ``MissingObject``
- ``MissingComplement``
- ``AllowsOmittedPronoun``
- ``OmittedPronoun``
- ``TakesWho``
- ``TakesWhich``
- ``What``
- ``Who``

### 出力

- ``Rendering``
- ``Token``
- ``SyntaxNode``
- ``Role``
