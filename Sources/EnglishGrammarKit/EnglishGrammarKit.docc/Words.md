# 第1章 語

文を作る、いちばん小さい部品です。品詞ごとにprotocolがあり、1つの単語が1つの型です。

## Overview

語は ``Word`` に準拠しています。品詞は、その下のprotocolです。

| 品詞 | protocol | 例 |
|---|---|---|
| 名詞 | ``Noun`` | phone, music, Emma |
| 代名詞 | ``Pronoun`` | she, it, someone |
| 動詞 | ``Verb`` | buy, go, be |
| 助動詞 | ``Modal`` | can, will |
| 形容詞 | ``Adjective`` | old, asleep |
| 副詞 | ``Adverb`` | quickly, always |
| 限定詞 | ``Determiner`` | the, a, my, this |
| 前置詞 | ``Preposition`` | on, to, about |
| 接続詞 | ``Conjunction`` | and, but |

学校文法では、限定詞を冠詞、所有格、指示形容詞などに分けます。名詞の前の同じ場所を取り合うので、ここでは1つにまとめています。

### 名詞は、数えられるかで分かれる

``Noun`` には3つの種類があります。違いは、**1語で名詞句になれるか**です。

| 種類 | 1語で名詞句か | 例 |
|---|---|---|
| ``CountableNoun`` | いいえ | a phone / phones |
| ``UncountableNoun`` | はい | music |
| ``ProperNoun`` | はい | Emma |

可算名詞の単数は、語のままでは文に入れません。型で見ると、`Phone` は ``Noun`` に準拠していても、``NounPhrase`` には準拠していないからです。`Music` は両方に準拠しています。

```swift
She {
  Like {
    Music()
  }
}
// → She likes music.

She {
  Like {
    Phone().plural()
  }
}
// → She likes phones.
```

```swift
She {
  Like {
    Phone()
  }
}
// error: 可算名詞の単数には a / the / my などが必要です

She {
  Like {
    Water().plural()
  }
}
// error: 不可算名詞は複数形になりません
```

coffee のような飲み物は、量で言うときは不可算名詞ですが、1杯ずつなら数えられます。つづりは同じでも、型は別です（``Beverage``, ``Serving``）。

```swift
She {
  Buy {
    Coffee()
  }
}
// → She buys coffee.

She {
  Buy {
    A {
      Coffee().serving()
    }
  }
}
// → She buys a coffee.
```

```swift
She {
  Buy {
    A {
      Coffee()
    }
  }
}
// error: 不可算名詞に a / every は付きません
```

### 代名詞は、1語で名詞句

``Pronoun`` は名詞句の代わりをする語です。だから、``Word`` であり、``NounPhrase`` でもあります。she と her のどちらになるかは、置いた場所で決まります。

```swift
She {
  Like {
    He()
  }
}
// → She likes him.
```

```swift
She {
  Like {
    The {
      He()
    }
  }
}
// error: 代名詞に冠詞や所有格は付きません
```

### 動詞は、取れるもので分かれる

動詞の分類は、後ろに何が要るかの違いです。1つの動詞が、いくつもの分類に入ります。eat は自動詞でも他動詞でもあるので、両方に準拠しています。分類は <doc:Patterns> で説明します。

```swift
She {
  Eat()
}
// → She eats.

She {
  Eat {
    A {
      Apple()
    }
  }
}
// → She eats an apple.
```

### 形容詞は、置ける場所で分かれる

どの形容詞も補語になれます。名詞の前にも置けるのは ``AttributiveAdjective`` だけです。asleep や afraid は、名詞の前に置けません。

```swift
The {
  Child()
}
.predicate {
  Be {
    Asleep()
  }
}
// → The child is asleep.
```

```swift
I {
  See {
    The {
      Child().adjective(.asleep)
    }
  }
}
// error: asleep は名詞の前に置けません。be などの補語にします
```

### 副詞は、置く場所が種類で決まる

``Adverb`` は動詞を説明します。様子を表す副詞は動詞の前か文の終わりに、頻度を表す副詞は一般動詞の前か be の後ろに入ります。場所はライブラリが選びます。

```swift
She {
  Go()
}
.frequency(.always)
// → She always goes.

She {
  Be {
    Busy()
  }
}
.frequency(.always)
// → She is always busy.

She {
  Work()
}
.manner(.hard)
// → She works hard.
```

```swift
She {
  Work()
}
.manner(.good)
// error: good は形容詞です。動詞を説明するのは副詞の well です
```

### 1語なら、ドットで書ける

`( )` に語を1つだけ渡す所は、ドットで書けます。SwiftUIの `.buttonStyle(.plain)` と同じ仕組みです。この本の例も、この書き方です。`.always` は `Always()` を短く書いたもので、`.frequency(Always())` と書いても同じ型になります。

```swift
She {
  Go()
}
.frequency(.always)
// → She always goes.

She {
  Buy {
    A {
      Phone().adjective(.old)
    }
  }
}
// → She buys an old phone.
```

場所に合わない語は、ドットで書いても弾かれます。

```swift
She {
  Work()
}
.manner(.always)
// error: always は頻度を表す副詞です
```

`{ }` の中では使えません。`{ .she }` だけでは、どの種類の語を探せばよいか、Swiftが決められないからです。中に書く部品は `Buy { It() }` のように書きます。1つだけ例外があり、`.degree { .very }` とは書けます。

### 単語を足す

単語の性質は、準拠するprotocolで書きます。

```swift
struct Keyboard: CountableNoun, RefersToThing {
  static let forms = CountableForms("keyboard")
}
struct Advice: UncountableNoun {
  static let spelling = Spelling("advice")
}
struct Emma: ProperNoun, RefersToPerson {
  static let spelling = Spelling("Emma")
}
struct Heavy: AttributiveAdjective {
  static let form = AdjectiveForm("heavy", .size)
}

struct DrinkVerb: IntransitiveVerb, TransitiveVerb {
  static let forms = VerbForms("drink", past: "drank", pastParticiple: "drunk")
}
let Drink = DrinkVerb()
```

足した単語もドットで書きたいときは、その語を渡す場所のprotocolに、staticなプロパティを足します。

```swift
struct Loudly: MannerAdverb {
  static let text = "loudly"
}
extension MannerAdverb where Self == Loudly {
  static var loudly: Self { Loudly() }
}

// She {
//   Work()
// }
// .manner(.loudly)
```

形容詞は ``AdjectivePhrase``、代名詞と、1語で名詞句になる名詞は ``SubjectPosition``、助動詞は ``Modal``、時の語は ``TimeExpression`` に足します。

## Topics

### 語

- ``Constituent``
- ``Word``

### 名詞

- ``Noun``
- ``CountableNoun``
- ``UncountableNoun``
- ``Beverage``
- ``Serving``
- ``ProperNoun``
- ``ActivityPlaceNoun``

### 代名詞

- ``Pronoun``
- ``PersonalPronoun``
- ``IndefinitePronoun``

### 名詞が指すもの

- ``RefersToPerson``
- ``RefersToThing``
- ``ReferentKind``
- ``Person``
- ``Thing``

### 形容詞

- ``Adjective``
- ``AttributiveAdjective``
- ``DescribesAction``
- ``AdjectiveCategory``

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

### 限定詞、前置詞、接続詞

- ``Determiner``
- ``Preposition``
- ``PlacePreposition``
- ``TakesActivityPlace``
- ``Conjunction``

### つづりと活用

- ``Spelling``
- ``InitialSound``
- ``CountableForms``
- ``PronounForms``
- ``AdjectiveForm``
- ``VerbForms``
