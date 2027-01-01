# 第6章 文型

動詞の周りに、何が必要かの型です。どの文型を使えるかは、動詞が決めます。

## Overview

動詞の分類がprotocolで、文型が型です。動詞が準拠しているprotocolに応じて、`{ }` の中に書けるものが決まります。書くと、``VerbFrame`` ができます。

| 文型 | 型 | 動詞 | 例 |
|---|---|---|---|
| 第1文型 | ``SV`` | ``IntransitiveVerb`` | She sleeps. |
| 第2文型 | ``SVC`` | ``LinkingVerb`` | She looks happy. |
| 第3文型 | ``SVO`` | ``TransitiveVerb`` | She likes music. |
| 第4文型 | ``SVOO`` | ``DitransitiveVerb`` | She gives him a book. |
| 第5文型 | ``SVOC`` | ``ComplexTransitiveVerb`` | She makes him happy. |
| 場所などが必要 | ``SVA``, ``SVOA`` | ``PrepositionalVerb``, ``PlacementVerb`` | She puts it on the table. |

### 自動詞と他動詞

自動詞は目的語を取りません。他動詞は目的語が必要です。

```swift
She {
  Sleep()
}
// → She sleeps.

She {
  Like {
    Music()
  }
}
// → She likes music.
```

```swift
She {
  Sleep {
    The {
      Room()
    }
  }
}
// error: sleep は自動詞です。目的語は取れません

She {
  Like()
}
// error: like は他動詞です。何が好きなのか、目的語が必要です
```

辞書の `[I]` や `[T]` との対応は、<doc:DictionaryLabels> にあります。

### 補語が必要な動詞

be や look は、主語と補語をつなぎます。名詞も補語にできるのは ``NominalLinkingVerb`` だけです。

```swift
She {
  Look {
    Happy()
  }
}
// → She looks happy.

She {
  Become {
    A {
      Teacher()
    }
  }
}
// → She becomes a teacher.
```

```swift
She {
  Look {
    A {
      Teacher()
    }
  }
}
// error: look の後ろに名詞を続けるときは、ふつう look like a teacher とします

She {
  Be {
    Teacher().plural()
  }
}
// error: 主語の人が単数なら、補語も単数にします
```

### 目的語を2つ取る動詞

第4文型は、第3文型に書き換えられます。受け手の前置詞は、give 型なら to、buy 型なら for です。

```swift
She {
  Give {
    He()
    A {
      Book()
    }
  }
}
// → She gives him a book.

She {
  Give {
    It()
    To {
      He()
    }
  }
}
// → She gives it to him.

She {
  Buy {
    It()
  }
}
.for {
  He()
}
// → She buys it for him.
```

```swift
She {
  Give {
    He()
    It()
  }
}
// error: 直接目的語が代名詞のときは、give it to him の形にします

She {
  Buy {
    It()
  }
}
.to {
  He()
}
// error: buy の受け手は to ではなく for で表します
```

### 目的語を説明する補語

第5文型の補語は、目的語を説明します。see や make では、動詞の原形も補語になります。

```swift
She {
  Call {
    It()
    A {
      Problem()
    }
  }
}
// → She calls it a problem.

She {
  Watch {
    He()
    Open {
      The {
        Box()
      }
    }
  }
}
// → She watches him open the box.
```

### 前置詞まで含めて覚える動詞

「〜を聞く」は listen to です。日本語の「を」につられると、前置詞を忘れます。

```swift
She {
  Listen {
    To {
      Music()
    }
  }
}
// → She listens to music.

She {
  Wait {
    For {
      He()
    }
  }
}
// → She waits for him.
```

```swift
She {
  Listen {
    Music()
  }
}
// error: listen は自動詞です。「〜を聞く」は listen to … で、To { … } に書きます

She {
  Arrive()
}
.to {
  The {
    City()
  }
}
// error: arrive には to ではなく at か in を使います

She {
  Discuss {
    It()
  }
}
.about {
  The {
    Movie()
  }
}
// error: discuss は他動詞です。about は要りません
```

### 場所が必要な動詞

put は、どこに置くかまで言わないと文になりません。

```swift
She {
  Put {
    It()
    On {
      The {
        Table()
      }
    }
  }
}
// → She puts it on the table.
```

```swift
She {
  Put {
    It()
  }
}
// error: put には場所も必要です
```

## Topics

### 文型

- ``SentencePattern``
- ``SV``
- ``SVC``
- ``SVO``
- ``SVOO``
- ``SVOC``
- ``SVA``
- ``SVOA``
- ``Place``

### 動詞の分類

- ``Verb``
- ``IntransitiveVerb``
- ``LinkingVerb``
- ``NominalLinkingVerb``
- ``TransitiveVerb``
- ``DitransitiveVerb``
- ``ComplexTransitiveVerb``
- ``TakesQuestion``
- ``TakesBareInfinitive``
- ``PerceptionVerb``
- ``CausativeVerb``
- ``PlacementVerb``

### 動詞と前置詞

- ``PrepositionalVerb``
- ``TakesObjectWithTo``
- ``TakesObjectWithFor``
- ``TakesObjectWithAt``
- ``GiveTypeVerb``
- ``BuyTypeVerb``
- ``MotionVerb``
- ``TakesTo``
- ``TakesDirectionAdverb``
- ``TakesAbout``
