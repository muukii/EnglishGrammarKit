# 第9章 準動詞

動詞句が、名詞や形容詞、副詞のように働く形です。to 不定詞、動名詞、原形不定詞があります。

## Overview

| 形 | ``Nominal`` 名詞 | ``Adjectival`` 形容詞 | ``Adverbial`` 副詞 | ``Complement`` 補語 |
|---|---|---|---|---|
| ``ToInfinitive`` | ○ | ○ | ○ | ○ |
| ``Gerund`` | ○ | | | ○ |
| ``BareInfinitive`` | | | | ○ |

どれも、主語のない動詞句（``VerbPhrase``）から作ります。時制と助動詞は付きません。

### to 不定詞の3つの用法

`ToInfinitive` が準拠しているprotocolが、そのまま3つの用法です。

#### 名詞的用法

主語や目的語になります。

```swift
She().predicate(Want(object: ToInfinitive(Buy(object: Gift().a()))))
// → She wants to buy a gift.
```

#### 形容詞的用法

名詞に後ろからかかります。関係代名詞の節と同じく、名詞にあたる場所が空きます。空くのは、目的語でも主語でもかまいません。

```swift
She().predicate(Want(object: Book().a().to { Read(object: $0) }))
// → She wants a book to read.

She().predicate(
  Want(object: Friend().a().to {
    $0.predicate(Help(object: She()))
  })
)
// → She wants a friend to help her.
```

#### 副詞的用法

目的を表します。

```swift
She().predicate(Come()).purpose(See(object: He())).tense(Past())
// → She came to see him.
```

#### 間違えると

```swift
She().predicate(Want(object: Book().a().to { _ in Read(object: It()) }))
// error: 空いた場所がありません

She().predicate(Go()).purpose(Study().modal(Can()))
// error: to 不定詞や動名詞の中に、助動詞は置けません

She().predicate(Come()).purpose(See(object: He()).tense(Past()))
// error: to 不定詞、動名詞、原形不定詞に時制は付きません
```

### 動名詞

名詞の働きだけをします。前置詞の後ろに動詞を続けるときは、to 不定詞ではなく動名詞です（``PrepositionObject``）。

```swift
She().predicate(Talk()).about(Gerund(Buy(object: Gift().plural())))
// → She talks about buying gifts.
```

```swift
She().predicate(Talk()).about(ToInfinitive(Buy(object: Gift().plural())))
// error: 前置詞の後ろに to 不定詞は置けません。動名詞にします
```

### 動名詞と to 不定詞の、どちらを取るか

目的語にどちらを取るかは、動詞ごとに決まっています。

| 動詞 | protocol | 例 |
|---|---|---|
| enjoy, discuss | ``TakesGerund`` | She enjoys buying gifts. |
| want, help | ``TakesToInfinitive`` | She wants to buy a gift. |
| like | 両方 | She likes buying gifts. / She likes to buy gifts. |

```swift
She().predicate(Enjoy(object: Gerund(Buy(object: Gift().plural()))))
// → She enjoys buying gifts.
```

```swift
She().predicate(Enjoy(object: ToInfinitive(Buy(object: Gift().plural()))))
// error: enjoy の後ろの動詞は、to 不定詞ではなく動名詞にします

She().predicate(Want(object: Gerund(Buy(object: Gift().a()))))
// error: want の後ろの動詞は、動名詞ではなく to 不定詞にします
```

### 原形不定詞

see や watch、make の補語になります。to は付きません。

```swift
She().predicate(
  Make(object: He(), complement: Open(object: Box().the()))
).tense(Past())
// → She made him open the box.
```

```swift
She().predicate(
  Watch(object: He(), complement: Open(object: Box().the()).perfect())
)
// error: 知覚動詞や使役動詞の補語は、完了形にしません
```

### 形式主語の it

長い主語は後ろに回して、前に ``FormalIt`` を置きます。`It` とは別の型です。評価を表す形容詞だけが使えます（``DescribesAction``）。

```swift
FormalIt().predicate(
  Be(complement: Great(), to: Watch(object: Movie().plural()))
)
// → It is great to watch movies.
```

```swift
FormalIt().predicate(Be(complement: Happy(), to: See(object: You())))
// error: happy は人の気持ちです
```

## Topics

### 準動詞の句

- ``VerbalPhrase``
- ``ToInfinitive``
- ``Gerund``
- ``BareInfinitive``

### 動詞の分類

- ``TakesGerund``
- ``TakesToInfinitive``

### 名詞にかかる to 不定詞

- ``IncompleteInfinitive``
- ``SubjectlessMissingObject``

### 主語

- ``FormalIt``
- ``FormalSVC``
- ``TakesFormalSubject``
