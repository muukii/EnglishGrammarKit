# 第5章 4つの働き

同じ部品でも、置いた場所で働きが変わります。できる働きは、型が準拠しているprotocolで分かります。

## Overview

| | ``Nominal`` 名詞 | ``Adjectival`` 形容詞 | ``Adverbial`` 副詞 | ``Complement`` 補語 |
|---|---|---|---|---|
| ``NounPhrase`` | ○ | | | ○ |
| ``AttributiveAdjective`` | | ○ | | ○ |
| ``Adjective`` | | | | ○ |
| ``Adverb`` | | | ○ | |
| ``PrepositionalPhrase`` | | ○ | ○ | |
| ``RelativeClause`` | | ○ | | |
| ``Gerund`` | ○ | | | ○ |
| ``ToInfinitive`` | ○ | ○ | ○ | ○ |
| ``BareInfinitive`` | | | | ○ |

この表は、型の宣言から読み取れます。逆に、``Nominal`` のページを開くと、名詞の働きをするものの一覧が見られます。

### 名詞の働き

主語や目的語になります。名詞句だけでなく、動名詞や to 不定詞も主語になれます。

```swift
Movie().the().predicate(Be(complement: Great()))
// → The movie is great.

Gerund(Watch(object: Movie().plural())).predicate(Be(complement: Great()))
// → Watching movies is great.

ToInfinitive(See(object: She())).predicate(Be(complement: Great()))
// → To see her is great.
```

語としては名詞でも、限定詞のない phone には、まだこの働きがありません。

```swift
Phone().predicate(Be(complement: Old()))
// error: 可算名詞の単数には a / the / my などが必要です
```

### 形容詞の働き

名詞にかかります。1語なら前から、句や節なら後ろからです。

```swift
She().predicate(Read(object: Book().the().old()))
// → She reads the old book.

She().predicate(Read(object: Book().the().on(Table().the())))
// → She reads the book on the table.

She().predicate(
  Read(object: Book().the().that {
    He().predicate(Buy(object: $0))
  })
)
// → She reads the book that he buys.

She().predicate(Want(object: Book().a().to { Read(object: $0) }))
// → She wants a book to read.
```

### 副詞の働き

動詞にかかります。外しても、文は成り立ちます。

```swift
She().predicate(Come()).manner(Quietly())
// → She quietly comes.

She().predicate(Come()).with(He())
// → She comes with him.

She().predicate(Come()).purpose(See(object: He()))
// → She comes to see him.

She().predicate(Come()).tense(Past(LastNight()))
// → She came last night.
```

### 補語

主語か目的語が、何であるか、どうであるかを説明します。副詞は補語になりません。

```swift
She().predicate(Be(complement: Teacher().a()))
// → She is a teacher.

She().predicate(Make(object: He(), complement: Happy()))
// → She makes him happy.

Problem().the().predicate(
  Be(complement: ToInfinitive(Buy(object: Gift().a())))
)
// → The problem is to buy a gift.
```

## Topics

### 働き

- ``Nominal``
- ``Adjectival``
- ``Adverbial``
- ``Complement``
- ``PrepositionObject``
