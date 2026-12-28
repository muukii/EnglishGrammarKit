# 第7章 時制と助動詞

時制、助動詞、完了、否定は、動詞の形を変えます。文に足す部品ではなく、動詞の性質です。

## Overview

副詞は ``ModifiedVerb`` で足しますが、時制は ``TensedVerb`` で動詞の形を決めます。``Tense`` は、語でも句でもないので ``Constituent`` ではありません。

```swift
Leave(subject: She()).tense(Past())
// 型: TensedVerb<VerbFrame<LeaveVerb, SV<She>, Complete>, Past<NoTime>>
```

### 先頭の1語だけが、時制を持つ

動詞のまとまりは、助動詞、have、動詞の順に並びます。時制を持つのは、先頭の1語です。

```swift
Buy(subject: She(), object: It()).tense(Past())
// → She bought it.

Buy(subject: She(), object: It()).perfect().tense(Past())
// → She had bought it.

Buy(subject: She(), object: It()).perfect().modal(Could())
// → She could have bought it.
```

だから、時制か助動詞のどちらかを、1回だけ付けられます。付けると、状態が ``Finite`` になります。

```swift
Go(subject: She()).modal(Can()).tense(Past())
// error: 助動詞の後ろは原形です

Go(subject: She()).modal(Will()).modal(Can())
// error: 助動詞は1つの節に1つだけです

Go(subject: She()).tense(Present()).tense(Past())
// error: 時制は1つの節に1回だけ付けます
```

### 時を表す語は、時制と一緒に渡す

yesterday は過去形とだけ使います。現在完了とも使えません。

```swift
Go(subject: She()).place(Home()).tense(Past(Yesterday()))
// → She went home yesterday.

Work(subject: She()).tense(Present(EveryDay()))
// → She works every day.
```

```swift
Go(subject: She()).tense(Present(Yesterday()))
// error: yesterday は過去形と一緒に使います

Buy(subject: She(), object: It()).perfect().tense(Present(Yesterday()))
// error: yesterday は過去形と一緒に使います
```

### 否定

be と助動詞には not をそのまま付け、ほかの動詞には do を足します。どちらかは、ライブラリが選びます。

```swift
Go(subject: She()).negative(.contracted)
// → She doesn't go.

Be(subject: She(), complement: Busy()).negative()
// → She is not busy.

Go(subject: She()).modal(Can()).negative()
// → She cannot go.
```

### 時制は、中の節にも届く

文に付けた時制は、関係代名詞の節の中にも届きます。節に自分の時制を付ければ、そちらになります。SwiftUIのEnvironmentと同じ流れ方です。

```swift
Like(
  subject: She(),
  object: Phone().the().that { Buy(subject: He(), object: $0) }
).tense(Past())
// → She liked the phone that he bought.

Like(
  subject: She(),
  object: Phone().the().that {
    Buy(subject: He(), object: $0).tense(Past())
  }
)
// → She likes the phone that he bought.
```

## Topics

### 時制

- ``Tense``
- ``Present``
- ``Past``
- ``TensedVerb``
- ``Finite``
- ``TakesTense``

### 時を表す語句

- ``TimeExpression``
- ``PresentTime``
- ``PastTime``
- ``NoTime``

### 助動詞

- ``Modal``
- ``ModalVerb``
- ``TakesModal``

### 完了形

- ``PerfectVerb``
- ``PerfectAuxiliary``
- ``Have``
- ``ContractedHave``

### 否定

- ``NegatedVerb``
- ``Negation``
- ``Not``
- ``ContractedNot``
- ``Contraction``
