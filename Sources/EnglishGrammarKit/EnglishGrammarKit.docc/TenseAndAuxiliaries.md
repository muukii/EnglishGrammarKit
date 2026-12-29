# 第7章 時制と助動詞

時制、助動詞、完了、否定は、動詞の形を変えます。文に足す部品ではなく、動詞の性質です。

## Overview

副詞は述語に足しますが、時制は節の型（``SubjectPredicate``）の先頭に入り、節全体にかかります。``Tense`` は、語でも句でもないので ``Constituent`` ではありません。

```swift
She { Leave() }.tense(Past())
// 型: SubjectPredicate<Past<NoTime>, She, VerbFrame<LeaveVerb, SV, Subjectless>, Affirmative, SimpleAspect, Complete>
```

### 先頭の1語だけが、時制を持つ

動詞のまとまりは、助動詞、have、動詞の順に並びます。時制を持つのは、先頭の1語です。

```swift
She { Buy { It() } }.tense(Past())
// → She bought it.

She { Buy { It() } }.perfect().tense(Past())
// → She had bought it.

She { Buy { It() } }.perfect().modal(Could())
// → She could have bought it.
```

だから、時制か助動詞のどちらかを、1回だけ付けられます。まだ決めていない節の先頭は ``UnstatedTense`` で、付けるとそこが置き換わります。

```swift
She { Go() }.modal(Can()).tense(Past())
// error: 助動詞の後ろは原形です

She { Go() }.modal(Will()).modal(Can())
// error: 助動詞は1つの節に1つだけです

She { Go() }.tense(Present()).tense(Past())
// error: 時制は1つの節に1回だけ付けます
```

### ドットでも書ける

`Past()` の代わりに `.past`、`Can()` の代わりに `.can` と書けます。どちらで書いても、同じ型です。

```swift
She { Leave() }.tense(.past)
// 型: SubjectPredicate<Past<NoTime>, She, VerbFrame<LeaveVerb, SV, Subjectless>, Affirmative, SimpleAspect, Complete>

She { Leave() }.tense(.past(.yesterday))
// → She left yesterday.

She { Leave() }.tense(.past(Last { Night() }))
// → She left last night.

She { Buy { It() } }.modal(.can).question()
// → Can she buy it?
```

```swift
She { Work() }.tense(.present(.yesterday))
// error: yesterday は過去形と一緒に使います
```

ほかの語のドットは <doc:Words> にあります。

### 時を表す語は、時制と一緒に渡す

yesterday は過去形とだけ使います。現在完了とも使えません。

```swift
She { Go() }.place(Home()).tense(Past(Yesterday()))
// → She went home yesterday.

She { Work() }.tense(Present(Every { Day() }))
// → She works every day.
```

every day は語ではなく、限定詞と名詞からできた名詞句です。時を表す名詞（``RefersToTime``）に every、last、this が付くと、前置詞なしで副詞の働きもします。学校文法では、副詞的目的格と呼びます。

```swift
She { Leave() }.tense(Past(Last { Night() }))
// → She left last night.

She { Leave() }.tense(Past(This { Morning() }))
// → She left this morning.
```

名詞句のままなので、主語にもなれます。

```swift
Last { Night() }.predicate { Be { Great() } }.tense(Past())
// → Last night was great.
```

last が付いた時は、過去形とだけ使います。the が付いた句は、そのままでは副詞の働きをしません。

```swift
She { Work() }.tense(Present(Last { Night() }))
// error: last が付いた時は、過去形と一緒に使います

She { Leave() }.tense(Past(The { Night() }))
// error: the が付いた名詞句は、そのままでは時を表す副詞の働きをしません

She { Leave() }.tense(Past(Last { Day() }))
// error: last day とは言いません
```

```swift
She { Go() }.tense(Present(Yesterday()))
// error: yesterday は過去形と一緒に使います

She { Buy { It() } }.perfect().tense(Present(Yesterday()))
// error: yesterday は過去形と一緒に使います
```

### 否定

否定も完了形も、1つの節に1回だけです。be と助動詞には not をそのまま付け、ほかの動詞には do を足します。どちらかは、ライブラリが選びます。

```swift
She { Go() }.negative(.contracted)
// → She doesn't go.

She { Be { Busy() } }.negative()
// → She is not busy.

She { Go() }.modal(Can()).negative()
// → She cannot go.
```

### 時制は、中の節にも届く

文に付けた時制は、関係代名詞の節の中にも届きます。節に自分の時制を付ければ、そちらになります。SwiftUIのEnvironmentと同じ流れ方です。

```swift
She {
  Like {
    The { Phone() }.that { phone in
      He { Buy { phone } }
    }
  }
}
.tense(Past())
// → She liked the phone that he bought.

She {
  Like {
    The { Phone() }.that { phone in
      He { Buy { phone } }.tense(Past())
    }
  }
}
// → She likes the phone that he bought.
```

## Topics

### 時制

- ``Tense``
- ``Present``
- ``Past``
- ``Finiteness``
- ``UnstatedTense``
- ``DecidedFiniteness``
- ``Nonfinite``

### 時を表す語句

- ``TimeExpression``
- ``PresentTime``
- ``PastTime``
- ``NoTime``
- ``RefersToTime``
- ``TimeDeterminer``
- ``TakesLast``

### 助動詞

- ``Modal``

### 完了形

- ``Aspect``
- ``SimpleAspect``
- ``PerfectAspect``
- ``PerfectAuxiliary``
- ``Have``
- ``ContractedHave``

### 否定

- ``Polarity``
- ``Affirmative``
- ``Negative``
- ``Negation``
- ``Not``
- ``ContractedNot``
- ``Contraction``
