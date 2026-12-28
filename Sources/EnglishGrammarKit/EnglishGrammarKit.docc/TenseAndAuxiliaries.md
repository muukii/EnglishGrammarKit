# 第7章 時制と助動詞

時制、助動詞、完了、否定は、動詞の形を変えます。文に足す部品ではなく、動詞の性質です。

## Overview

副詞は述語に足しますが、時制は節の型（``SubjectPredicate``）の先頭に入り、節全体にかかります。``Tense`` は、語でも句でもないので ``Constituent`` ではありません。

```swift
She().predicate(Leave()).tense(Past())
// 型: SubjectPredicate<Past<NoTime>, She, VerbFrame<LeaveVerb, SV, Subjectless>, Affirmative, SimpleAspect, Complete>
```

### 先頭の1語だけが、時制を持つ

動詞のまとまりは、助動詞、have、動詞の順に並びます。時制を持つのは、先頭の1語です。

```swift
She().predicate(Buy(object: It())).tense(Past())
// → She bought it.

She().predicate(Buy(object: It())).perfect().tense(Past())
// → She had bought it.

She().predicate(Buy(object: It())).perfect().modal(Could())
// → She could have bought it.
```

だから、時制か助動詞のどちらかを、1回だけ付けられます。まだ決めていない節の先頭は ``UnstatedTense`` で、付けるとそこが置き換わります。

```swift
She().predicate(Go()).modal(Can()).tense(Past())
// error: 助動詞の後ろは原形です

She().predicate(Go()).modal(Will()).modal(Can())
// error: 助動詞は1つの節に1つだけです

She().predicate(Go()).tense(Present()).tense(Past())
// error: 時制は1つの節に1回だけ付けます
```

### 時を表す語は、時制と一緒に渡す

yesterday は過去形とだけ使います。現在完了とも使えません。

```swift
She().predicate(Go()).place(Home()).tense(Past(Yesterday()))
// → She went home yesterday.

She().predicate(Work()).tense(Present(EveryDay()))
// → She works every day.
```

```swift
She().predicate(Go()).tense(Present(Yesterday()))
// error: yesterday は過去形と一緒に使います

She().predicate(Buy(object: It())).perfect().tense(Present(Yesterday()))
// error: yesterday は過去形と一緒に使います
```

### 否定

否定も完了形も、1つの節に1回だけです。be と助動詞には not をそのまま付け、ほかの動詞には do を足します。どちらかは、ライブラリが選びます。

```swift
She().predicate(Go()).negative(.contracted)
// → She doesn't go.

She().predicate(Be(complement: Busy())).negative()
// → She is not busy.

She().predicate(Go()).modal(Can()).negative()
// → She cannot go.
```

### 時制は、中の節にも届く

文に付けた時制は、関係代名詞の節の中にも届きます。節に自分の時制を付ければ、そちらになります。SwiftUIのEnvironmentと同じ流れ方です。

```swift
She().predicate(
  Like(object: Phone().the().that {
    He().predicate(Buy(object: $0))
  })
).tense(Past())
// → She liked the phone that he bought.

She().predicate(
  Like(object: Phone().the().that {
    He().predicate(Buy(object: $0)).tense(Past())
  })
)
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
