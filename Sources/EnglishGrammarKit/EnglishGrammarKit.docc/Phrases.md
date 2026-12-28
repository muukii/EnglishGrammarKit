# 第2章 句

いくつかの語が集まって、1つの品詞のように働くまとまりです。主語と動詞の組は入っていません。

## Overview

句は ``Phrase`` に準拠しています。

| 句 | 型 | 例 |
|---|---|---|
| 名詞句 | ``NounPhrase`` | the old phone |
| 前置詞句 | ``PrepositionalPhrase`` | on the table |
| 動詞句 | ``VerbPhrase`` | buy a gift |
| 準動詞の句 | ``VerbalPhrase`` | to buy a gift, buying a gift |

動詞句は <doc:Clauses>、準動詞の句は <doc:Verbals> で説明します。

### 限定詞が、名詞を名詞句にする

phone は語で、the phone は句です。限定詞を付けると、型も変わります。

```swift
Phone()
// 型: Phone

Phone().the()
// 型: DeterminedNoun<Phone, The>

Phone().the().old()
// 型: DeterminedNoun<ModifiedNoun<Phone, Old>, The>
```

形容詞は、the の前に書いても後に書いても、型では限定詞の内側に入ります。the [old phone] というまとまりだからです。

形容詞を付けただけでは、まだ名詞句になりません。old phone は、名詞と名詞句の途中の形です。

```swift
She().predicate(Buy(object: Phone().the().old()))
// → She buys the old phone.
```

```swift
She().predicate(Buy(object: Phone().old()))
// error: 可算名詞の単数には a / the / my などが必要です
```

名詞、途中の形、名詞句をまとめたものが ``NounHeaded`` です。

### 限定詞は1つだけ

a / the / my / this は同じ場所に入るので、2つは付けられません。どれを付けられるかは、名詞の形で決まります。

| 限定詞 | 付けられるもの |
|---|---|
| a, every | 可算名詞の単数 |
| many, these | 複数形 |
| much | 不可算名詞 |
| this | 単数と不可算名詞 |
| the, my | どれにも |

```swift
She().predicate(Buy(object: Phone().plural().many()))
// → She buys many phones.

She().predicate(Like(object: Water().this()))
// → She likes this water.
```

```swift
She().predicate(Buy(object: Phone().my().the()))
// error: a / the / my / this などは、1つの名詞に1つだけです

She().predicate(Buy(object: Water().a()))
// error: 不可算名詞に a / every は付きません

She().predicate(Buy(object: Phone().plural().much()))
// error: 可算名詞には much ではなく many を使います
```

### 複数形と不可算名詞は、限定詞がなくても名詞句

``PluralNoun`` と ``UncountableNoun`` は、そのままで名詞句です。the や my を付けることもできます。

```swift
She().predicate(Like(object: Dog().plural().big()))
// → She likes big dogs.
```

### 前置詞句は、付けた所で働きが変わる

``PrepositionalPhrase`` は、前置詞と目的語のまとまりです。名詞に付けると形容詞の働き、節に付けると副詞の働きをします。英文が同じでも、型は違います。

```swift
I().predicate(See(object: Man().the().in(Room().the())))
// → I see the man in the room.

I().predicate(See(object: Man().the())).in(Room().the())
// → I see the man in the room.
```

1つめは「部屋にいる男を見る」、2つめは「部屋で男を見る」です。

前置詞の後ろにも名詞句が要ります。

```swift
She().predicate(Go()).to(City())
// error: 可算名詞の単数には a / the / my などが必要です
```

go to school のように、本来の目的で行く場所だけは、冠詞が要りません（``ActivityPlaceNoun``）。

```swift
She().predicate(Go()).to(School())
// → She goes to school.
```

## Topics

### 句

- ``Phrase``

### 名詞句

- ``NounPhrase``
- ``DeterminedNoun``
- ``PluralNoun``
- ``ModifiedNoun``
- ``NounHeaded``

### 名詞の形

- ``NounForm``
- ``NeedsDeterminer``
- ``BarePlural``
- ``Uncountable``
- ``Determined``
- ``Pronominal``
- ``ProperName``
- ``Indefinite``

### 形ごとに付けられるもの

- ``UndeterminedForm``
- ``SingularCountForm``
- ``PluralCountForm``
- ``MassForm``
- ``PluralizableForm``
- ``TakesAdjective``
- ``DescribableForm``
- ``TakesPrepositionalPhrase``
- ``DirectObjectForm``

### 単数と複数

- ``GrammaticalNumber``
- ``Singular``
- ``Plural``
- ``TakesThis``
- ``TakesThese``

### 前置詞句

- ``PrepositionalPhrase``
- ``PlacePhrase``
