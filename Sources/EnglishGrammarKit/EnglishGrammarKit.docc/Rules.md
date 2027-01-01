# 付録A 規則の一覧

どの規則が、どの型で表されているかの表です。

## Overview

- 「弾かれる例」は、リポジトリの `Rejected/` にあるファイルです。想定した理由でコンパイルに失敗することを、テストのたびに確かめています。
- 「出典」は <doc:Sources> の番号です。空いている行は、基本的な規則として、文献との照合をしていないものです。

### 1. 名詞と限定詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 可算名詞の単数は、限定詞が付いて初めて名詞句になる | ``CountableNoun``, ``NounPhrase`` | `NounPhrase/SingularNeedsDeterminer`, `NounPhrase/SingularSubject`, `NounPhrase/SingularComplement` | 1 |
| 形容詞を付けただけでは、名詞句にならない | ``ModifiedNoun`` | `NounPhrase/AdjectiveIsNotDeterminer` | 1 |
| 複数形、不可算名詞、代名詞は、1語で名詞句になる | ``PluralNoun``, ``UncountableNoun``, ``Pronoun`` | | 1, 28 |
| 前置詞の後ろでも同じ | ``PrepositionObject`` | `NounPhrase/SingularNeedsDeterminerAfterPreposition` | 1 |
| 本来の目的で行く school などは、前置詞の後ろで冠詞が要らない | ``ActivityPlaceNoun`` | | 2 |
| 限定詞は1つだけ | ``UndeterminedForm``, ``Determined`` | `NounPhrase/OneDeterminer` | 3 |
| 代名詞に限定詞は付かない | ``Pronominal`` | `NounPhrase/DeterminerOnPronoun` | |
| 固有名詞に限定詞は付けない | ``ProperNoun``, ``ProperName`` | `NounPhrase/DeterminerOnName` | |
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
| 目的語の補語が人なら、目的語と数をそろえる | ``ComplexTransitiveVerb`` | `ClausePattern/ObjectComplementNumber` | |
| 目的語のあとに原形を続けられるのは、知覚動詞と使役動詞、help だけ | ``TakesBareInfinitive``, ``PerceptionVerb``, ``CausativeVerb`` | `ClausePattern/BareInfinitive`, `Verbal/BareInfinitiveAfterWantHim` | 18, 19, 96 |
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
| last が付いた時は過去形と使う。every と this は現在形とも使える | ``Last``, ``PresentTime`` | `Tense/PresentWithLastNight` | 32 |
| 時を表す名詞句は、every / last / this が付くと、前置詞なしで副詞の働きをする | ``RefersToTime``, ``TimeDeterminer`` | `Tense/TheNightAsTime`, `Tense/NightAsTime`, `Tense/PhoneAsTime` | 32, 33 |
| last day や last morning とは言わない | ``TakesLast`` | `Tense/LastDay`, `Tense/LastMorning`, `Tense/LastBeforePhone` | |
| 現在完了は、yesterday のような終わった時の語と使わない | ``PresentTime``, ``PerfectAspect`` | `Tense/PerfectWithYesterday` | 20 |
| 時制を持てるのは、動詞のまとまりの先頭だけ。時制は1つの節に1回 | ``Finiteness``, ``UnstatedTense`` | `Tense/TenseTwice`, `Tense/TenseTwiceInQuestion` | 21 |
| 助動詞の後ろは原形で、時制は付かない | ``Modal``, ``DecidedFiniteness`` | `Modal/TenseAfterModal`, `Modal/ModalAfterTense` | 21 |
| 完了形は1つの節に1つだけ | ``SimpleAspect``, ``PerfectAspect`` | `Modal/RepeatedPerfect`, `Modal/RepeatedPerfectAfterQuestion` | |
| 短縮形の 've や 's は、主語に付く | ``ContractedHave`` | `Modal/ContractedPerfectWithoutSubject` | |
| 否定は1つの節に1つだけ | ``Affirmative``, ``Negative`` | `Modal/RepeatedNegative`, `Modal/RepeatedNegativeAfterQuestion` | |
| 助動詞は2つ重ねられない | ``Modal``, ``Finiteness`` | `Modal/TwoModals` | 21 |
| to や -ing の中に助動詞は置けない | ``Nonfinite`` | `Modal/InsideInfinitive` | 21 |

### 6. 関係代名詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 節の中で、先行詞の場所を空ける | ``Incomplete``, ``Gap`` | `RelativeClause/FilledTwice`, `RelativeClause/FilledTwiceInLongSentence` | 16 |
| 空いた場所は1つだけ | ``MissingSubject``, ``MissingObject`` | `RelativeClause/UsedTwice` | |
| 省略できるのは、主語以外の関係代名詞 | ``AllowsOmittedPronoun`` | `RelativeClause/OmittedSubject` | 16 |
| who は人、which は物 | ``TakesWho``, ``TakesWhich`` | `RelativeClause/WhoForThing`, `RelativeClause/WhichForPerson` | 16 |
| 空いた場所は、すぐ前の名詞のもの | ``Gap`` | `RelativeClause/WrongGapInNestedClause`, `RelativeClause/WrongGapBetweenThings` | |
| 形容詞、限定詞、前置詞句は、関係代名詞の節より先に付ける | ``DescribedNoun``, ``Described`` | `RelativeClause/AdjectiveAfterClause`, `RelativeClause/DeterminerAfterClause`, `RelativeClause/PrepositionAfterClause` | |
| 先行詞にも限定詞が要る | ``NounPhrase`` | `RelativeClause/BeforeDeterminer` | 1 |

### 7. 疑問文

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 関係代名詞の節は、疑問文の語順にならない | ``Statement`` | `Question/InsideRelativeClause` | |
| 出来上がった疑問文から、あとで場所を空けない | ``Asked`` | `Question/GapAfterQuestion` | |
| 疑問文にするのは1回だけ | ``Asked`` | `Question/QuestionTwice` | |
| what や who で尋ねるものは、文から抜ける | ``Gap``, ``Question`` | `Question/WhatFilledTwice`, `IndirectQuestion/FilledTwice` | |
| 間接疑問文は、平叙文の語順のまま。Yes / No の疑問文には whether が付く | ``IndirectQuestion`` | | 87, 88, 91, 93 |
| 疑問文を中に入れられるかは、動詞で決まる。物を目的語に取れるかとは別 | ``TakesQuestion``, ``TransitiveVerb`` | `IndirectQuestion/ThingAfterWonder`, `IndirectQuestion/QuestionAfterLike`, `IndirectQuestion/QuestionAfterUse` | 88, 92 |
| 相手と疑問文を並べられるのは、ask のように相手も取れる動詞だけ | ``TakesQuestion``, ``DitransitiveVerb`` | `IndirectQuestion/PersonAfterWonder` | |
| 動詞の中に入れる節は、疑問文にする | ``IndirectQuestion``, ``Asked`` | `IndirectQuestion/StatementAfterWonder` | |
| 間接疑問文の中では、外の名詞の場所を空けない | ``Gap`` | `IndirectQuestion/GapFromOutside` | |

### 8. 準動詞

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 主語は1つの節に1つだけ | ``SubjectPosition``, ``VerbPhrase`` | `ClausePattern/SubjectInsidePredicate` | |
| 主語がなければ、文にならない | ``VerbPhrase``, ``Sentence`` | `Verbal/GerundAlone` | |
| 動詞句のままでは、主語や目的語になれない | ``VerbPhrase``, ``Nominal`` | `Verbal/VerbPhraseAsSubject` | |
| to 不定詞や原形不定詞に、時制は付かない | ``Nonfinite`` | `Verbal/TenseInInfinitive`, `Verbal/TenseInBareInfinitive` | 18, 19 |
| 動詞のすぐ後ろに原形を続けられるのは、help だけ | ``TakesBareInfinitiveObject`` | `Verbal/BareInfinitiveAfterWant`, `Verbal/BareInfinitiveAfterLike`, `Verbal/BareInfinitiveAfterGet` | 96 |
| 動詞の後ろに続ける原形は、完了形にしない | ``TakesBareInfinitive``, ``TakesBareInfinitiveObject``, ``SimpleAspect`` | `Verbal/PerfectBareInfinitive`, `Verbal/PerfectAfterHelp` | |
| be の補語に動詞の原形を置けるのは、主語の中で do の目的語が空いているときだけ | ``SubjectWithDo``, ``NeedsSubjectWithDo`` | `Verbal/BareInfinitiveWithoutDo`, `Verbal/BareInfinitiveAfterAllHeLikes`, `Verbal/BareInfinitiveWhenDoHasObject`, `Verbal/BareInfinitiveAfterGap`, `Verbal/BareInfinitiveInInfinitive`, `Verbal/BareInfinitiveAfterLook`, `Verbal/TenseInActionComplement` | 34 |
| 準動詞にする動詞に、主語は書かない | ``VerbPhrase``, ``Subjectless`` | `Verbal/SubjectInGerund` | |
| 動名詞は、主語や目的語、前置詞の目的語になれる | ``Gerund``, ``Nominal`` | | 22 |
| 前置詞の後ろの動詞は、to 不定詞ではなく動名詞にする | ``PrepositionObject`` | `Verbal/InfinitiveAfterPreposition`, `Verbal/VerbPhraseAfterPreposition` | 100 |
| look forward to の to は前置詞なので、後ろの動詞は動名詞にする | ``TakesObjectWithTo``, ``Gerund`` | `Verbal/InfinitiveAfterLookForward`, `Verbal/GerundAfterLookForward` | 100 |
| 目的語に動名詞を取るか、to 不定詞を取るかは、動詞で決まる | ``TakesGerund``, ``TakesToInfinitive`` | `Verbal/InfinitiveAfterEnjoy`, `Verbal/InfinitiveAfterDiscuss`, `Verbal/GerundAfterWant`, `Verbal/GerundAsObject` | 26 |
| 名詞にかかる to 不定詞では、名詞にあたる場所が空く | ``ToInfinitive``, ``IncompleteInfinitive`` | `Verbal/InfinitiveFilledTwice`, `Verbal/SubjectInInfinitive`, `Verbal/ModalInNounInfinitive`, `Verbal/TenseInNounInfinitive` | 23 |
| 目的語を取る動名詞に、冠詞は付かない | ``Gerund`` | `Verbal/ArticleOnGerund` | |
| 目的は to 不定詞で表せる | ``ToInfinitive`` | | 23 |
| 本当の主語を後ろに回すとき、前に置くのは形式主語の it | ``FormalIt``, ``TakesFormalSubject`` | `Verbal/RealItAsFormalSubject` | 24 |
| 形式主語の it には、本当の主語が要る | ``FormalIt``, ``NeedsFormalSubject`` | `Verbal/FormalItWithoutRealSubject` | |
| it is … to の … には、行為の評価を表す形容詞が入る。人の気持ちは入らない | ``DescribesAction`` | `Verbal/FeelingWithFormalSubject` | 23 |

### 9. 文と文をつなぐ

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| and や but でつなぐ文には、それぞれ主語と動詞がある | ``CompoundSentence``, ``Statement`` | `CompoundSentence/WithoutSubject` | 25 |
| 疑問文は最後に置く | ``Statement``, ``Question`` | `CompoundSentence/QuestionFirst` | |

### 10. 入れ子で書く形

中心の語が必要とするものは、`{ }` の中に書きます。文型の規則は、3章と同じです。

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| 主語の中には、述語を1つだけ書く | ``SubjectPosition``, ``VerbPhrase`` | `Nesting/ObjectAsPredicate`, `Nesting/ObjectAsLongPredicate`, `Nesting/TwoPredicates`, `Nesting/TwoSubjects`, `Nesting/SubjectInLongPredicate` | |
| 動詞の中には、その動詞が必要とするものを書く。多くても2つ | ``SentencePattern`` | `Nesting/MissingObject`, `Nesting/ThreeParts` | |
| 名詞が2つ並んで、文型が決まらない make は、名前を付けて書き分ける | ``SVOO``, ``SVOC`` | `Nesting/AmbiguousNouns`, `ClausePattern/NamedPartNeedsDeterminer` | |
| 可算名詞の単数は、`{ }` の中でも限定詞が要る | ``CountableNoun``, ``NounPhrase`` | `Nesting/LongSubjectNeedsDeterminer`, `Nesting/SecondObjectNeedsDeterminer`, `Nesting/NounAfterPreposition`, `Nesting/PrepositionNeedsDeterminer`, `Nesting/DeepInLongSentence` | 1 |
| 前置詞の中には、目的語になる名詞句か動名詞を書く | ``PrepositionObject`` | `Nesting/VerbAfterPreposition` | |
| 時制は節に付ける。中の動詞句には付かない | ``Nonfinite`` | `Nesting/TenseInPredicate` | 21 |
| 否定と完了形は、中と外を合わせて1つだけ | ``Affirmative``, ``SimpleAspect`` | `Nesting/NegativeInsideAndOutside`, `Nesting/PerfectInsideAndOutside` | |
| 準動詞の中に、主語は書かない | ``VerbPhrase``, ``Subjectless`` | `Nesting/SubjectInGerund` | |
| 節の中で、先行詞の場所を空ける | ``Gap`` | `Nesting/FilledGap` | 16 |

### 11. 程度と比較

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| very や as が付くのは、程度のある形容詞と副詞だけ | ``Gradable`` | `Degree/DegreeOnUngradableAdjective`, `Degree/DegreeOnUngradableAdverb` | 29 |
| 程度の語は1つだけ | ``DegreeWord``, ``Graded`` | `Degree/TwoDegrees` | |
| 程度が付いても、形容詞は形容詞、副詞は副詞の働きをする | ``Graded`` | `Degree/AdjectiveOnVerb`, `Degree/GradedAdjectiveOnVerb`, `Degree/AdverbAsComplement` | |
| 1つめの as は程度の副詞、2つめの as は節をつなぐ語 | ``As``, ``ComparisonClause`` | `Degree/AsOutsideDegree`, `Degree/VeryWithClause` | 30 |
| as … as が付いた形容詞は、そのままでは名詞の前に置けない | ``As`` | `Degree/AsBeforeNoun` | |
| 比べる節は、肯定の平叙文1つ | ``ComparisonClause`` | `Degree/NegativeComparison`, `Degree/QuestionInComparison`, `Degree/NothingToCompare` | |
| 比べる節では、前と同じ動詞句や補語を省ける | ``Elliptical`` | `Degree/EllipsisAlone`, `Degree/TwoModalsInComparison` | 31 |
| be で終わる節と比べられるのは、形容詞だけ | ``OmitsComplement`` | `Degree/AdverbComparedWithBe` | |
| it is を省いて残せるのは、可能や必要を言う形容詞 | ``ReducedClause``, ``DescribesPossibility`` | `Degree/AsSoonAsHappy`, `Degree/ReducedAlone`, `Degree/AdverbBeforeReduction`, `Degree/AdverbAfterReduction`, `Degree/FormalItWithoutRealSubject` | |

### 12. ドットで書く形

ドットで書いても、規則とエラーの説明は同じです。

| 規則 | 型 | 弾かれる例 | 出典 |
|---|---|---|---|
| `.past` と `.present` に渡せるのは、その時制と使える時の語句だけ | ``PastTime``, ``PresentTime`` | `DotSyntax/PresentWithYesterday`, `DotSyntax/PresentWithLastNight`, `DotSyntax/NightAsTime`, `DotSyntax/PhoneAsTime` | 32, 33 |
| 時制は1つの節に1回で、助動詞とは一緒に付かない | ``Finiteness``, ``UnstatedTense`` | `DotSyntax/TenseTwice`, `DotSyntax/TenseAfterModal` | 21 |
| 副詞は、種類に合う場所にだけ書ける | ``MannerAdverb``, ``PlaceAdverb``, ``DirectionAdverb`` | `DotSyntax/FrequencyAsManner`, `DotSyntax/AdjectiveOnVerb`, `DotSyntax/HomeWithoutMotion` | |
| asleep などは、名詞の前に置けない | ``AttributiveAdjective`` | `DotSyntax/AsleepBeforeNoun` | 5, 6 |
| `( )` にドットで書けるのは1語だけ。句は `{ }` の中に書く | ``PastTime``, ``PresentTime`` | `DotSyntax/PhraseInParentheses` | |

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
- **人どうし以外の数:** They are a team. や The problem is my friends. が正しいので、制限していません。
- **まったく同じ名詞句の入れ子:** ``Gap`` が見分けるのは名詞句の型です。`The { Phone() }` の節の中に、もう1つ `The { Phone() }` の節を入れると、取り違えを見つけられないことがあります。疑問詞も同じです。`Who { … }` の中に、もう1つ `Who { … }` を入れ、内側で外側の人を使っても、見つけられません。
- **get to talking の動詞:** think や talk のような動詞でよく使う形です。ほかの動詞を入れても通ります。
- **気持ちの理由を表す to 不定詞:** I am happy to see you. は、いまは目的の形で書けます。英文は同じですが、木では「何のために」と出ます。
- **分詞:** a sleeping child や a phone made in Japan は、まだ書けません。
- **ほかの従属節:** because や when の節（副詞節）、I think that … の節（名詞節）は、まだありません。
- **同じ種類の説明の順番:** 形容詞どうし、副詞や前置詞句どうしは、書いた順が型に残ります。型の並びを、型だけで並べ替えることができないからです。
- **比べるものの重なり:** as tall as she is tall のように、省くはずの語を書いた節も通ります。
- **省いた語の中身:** as he can の後ろに何が省かれているかは、木に出ますが、型では文の動詞と結び付いていません。
- **時の句の組み合わせ:** this day や this night は、ふつう today や tonight と言いますが、弾けません。on last night のような、余計な前置詞も弾けません。
- **1語だけの all:** all は、ふつう後ろの節と一緒に使います。She likes all. のように、all だけを置いた文も通ります。
- **what で始まる分裂文:** What he did was … は、まだ書けません。All that he did was … は書けます。
- **自分で足した単語:** 間違った protocol への準拠は防げません。単語の性質は、書く人が決めます。

### 分け方が分かれるところ

- **名詞句の範囲:** old phone のような途中の形を、名詞句の一種とする文法書も、N′ と呼ぶ文法書もあります。ここでは、文に入れられるものだけを ``NounPhrase`` とし、途中の形は ``NounHeaded`` にしています。
- **動名詞句や to 不定詞句:** 学校文法では句です。主語のない節（非定形節）とする文法書もあります。ここでは学校文法に合わせました。
- **語であり句でもあるもの:** music や she は、語であり、1語の名詞句でもあります。型も両方に準拠しています。
- **5文型:** 日本の学校文法に合わせました。be や put の場所を独立させて、SVA と SVOA を足した7文型で分ける文法書もあります（11）。場所が要る動詞は、``PlacementVerb`` として別にしています。
- **限定詞:** 学校文法の冠詞、所有格、指示形容詞、数量の形容詞をまとめています。many を形容詞とする見方もあり、the many books は正しい英語ですが、ここでは書けません（3）。
- **look / seem + 名詞:** 英国の教材には、like なしの形も載っています（8）。広く通じる形だけを通します。
- **give him it:** 実際に使う人もいます（10）。学習用に、give it to him だけを通します。
- **arrive to:** 使われることはありますが、at が標準的です（14）。
- **主語と補語の数:** 多くの場合にそろいますが、明文の規則を確かめられる文献は見つけられませんでした。例外のない「人どうし」だけを規則にしました。
- **不定詞の副詞:** to quietly open のように、to と動詞の間に入れます。避けるべきだとする立場もあります。
- **be + 前置詞句:** 5文型では SV や SVC に入れる立場があります。ここでは必要な前置詞句として ``SVA`` にしています。
- **分裂文の be:** All he did was treat you. の was は、学校文法では連結動詞です。助動詞に分類する文法書もあります。ここでは ``SVC`` にしています。
- **last:** 限定詞の位置に入るので、限定詞にしました。限定詞のない形容詞とする見方もあります。the last phone（最後の電話）の last は形容詞で、まだ書けません。
- **2つめの as:** 接続詞とする辞書に合わせました（30）。節を取る前置詞とする文法書もあります。
- **possible の it is:** as soon as possible は it is の省略と説明されますが、もとから形容詞だけの形だとする見方もあります。ここでは、省略として組み立てます。
- **It is me:** be の補語の代名詞は、目的格にしています。It is I とする立場もあります。
