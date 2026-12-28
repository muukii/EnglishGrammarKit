# 第8章 関係詞節

形は従属節で、形容詞の働きをします。先行詞にあたる場所が、節の中で空きます。

## Overview

``RelativeClause`` は、``Clause`` であり ``Adjectival`` でもあります。

`that` のクロージャが受け取る ``Gap`` は、前の名詞が抜けたあとの場所です。その場所を、節の中でちょうど1回使います。

```swift
She().predicate(
  PickUp(object: Phone().the().that { phone in
    He().predicate(Leave(object: phone))
  })
).tense(Past())
// → She picked up the phone that he left.
```

he left の後ろに目的語がないのは、`left` の目的語が `phone` としてすでに渡されているからです。

```swift
She().predicate(
  PickUp(object: Phone().the().that { _ in
    He().predicate(Leave(object: It()))
  })
)
// error: 節に空いた場所がありません
```

### どこが空いたか

| 空いた場所 | 状態 | 例 |
|---|---|---|
| 主語 | ``MissingSubject`` | the man who ▢ left |
| 目的語 | ``MissingObject`` | the phone that he left ▢ |
| 前置詞の目的語 | ``MissingPrepositionObject`` | the table that he left it on ▢ |
| 補語 | ``MissingComplement`` | what it is ▢ |

```swift
I().predicate(
  See(object: Table().the().that {
    He().predicate(Leave(object: It())).tense(Past()).on($0)
  })
)
// → I see the table that he left it on.
```

### 省略できるのは、主語以外

目的語の場所が空いているときは、関係代名詞を省略できます。主語のときは省略できません。

```swift
I().predicate(
  See(object: Phone().the().that(.omitted) {
    He().predicate(Leave(object: $0)).tense(Past())
  })
)
// → I see the phone he left.
```

```swift
I().predicate(
  See(object: Man().the().that(.omitted) {
    $0.predicate(Leave()).tense(Past())
  })
)
// error: 主格の関係代名詞は省略できません
```

### who は人、which は物

```swift
I().predicate(
  See(object: Man().the().who {
    $0.predicate(Leave()).tense(Past())
  })
)
// → I see the man who left.
```

```swift
I().predicate(
  See(object: Phone().the().who {
    He().predicate(Leave(object: $0))
  })
)
// error: who は人に使います。物には which か that を使います
```

### 形容詞や限定詞は、節より先に付ける

節は、出来上がった名詞句を説明します。だから、節を付けたあとの名詞句（``DescribedNoun``）には、限定詞も形容詞も付けられません。

```swift
I().predicate(
  See(object: Phone().the().that {
    He().predicate(Leave(object: $0))
  }.old())
)
// error: 形容詞は、that の節や to 不定詞より先に付けます
```

### 節の中に節を入れる

``Gap`` は、どの名詞の場所かを型で覚えています。外側の名詞の場所を、内側の節で使うとコンパイルできません。

```swift
I().predicate(
  See(object: Man().the().who { man in
    man.predicate(
      Buy(object: Phone().the().that { phone in
        She().predicate(Leave(object: phone))
      })
    )
  })
).tense(Past())
// → I saw the man who bought the phone that she left.
```

```swift
I().predicate(
  See(object: Man().the().who { man in
    She().predicate(
      Buy(object: Phone().the().that { phone in
        man.predicate(Leave())
      })
    )
  })
)
// error: この節では、外側の名詞の空いた場所を使っています
```

## Topics

### 関係詞節

- ``RelativeClause``
- ``DescribedNoun``
- ``Described``
- ``RelativePronoun``
- ``RelativeThat``
- ``RelativeWho``
- ``RelativeWhich``
- ``OmittedPronoun``

### 空いた場所

- ``Gap``
- ``Antecedent``
- ``Incomplete``
- ``MissingSubject``
- ``MissingObject``
- ``MissingPrepositionObject``
- ``MissingComplement``

### 規則

- ``AllowsOmittedPronoun``
- ``TakesWho``
- ``TakesWhich``
- ``StrandedPreposition``
