# 第4章 文

言い切れるまとまりです。`render()` で英文と木にできます。

## Overview

独立節は、それだけで文です。だから、そろった節は ``Clause`` であり、``Sentence`` でもあります。

| 文 | 作り方 | 例 |
|---|---|---|
| 単文 | 独立節が1つ | He left. |
| 重文 | 独立節を and や but でつなぐ | He left, but she came. |
| 複文 | 節の中に従属節が入る | I like the phone that he left. / I know what he left. |

```swift
He {
  Leave()
}
.tense(.past)
// → He left.
```

### 疑問文は、文を作り直したもの

`question()` で、Yes / No で答える疑問文になります。do が要るか、be を前に出すかは、ライブラリが決めます。

```swift
She {
  Go()
}
.tense(.past)
.question()
// → Did she go?

She {
  Be {
    Busy()
  }
}
.question()
// → Is she busy?

She {
  Go()
}
.modal(.can)
.question()
// → Can she go?
```

### 疑問詞は、尋ねるものの場所を空ける

`What` と `Who` は、尋ねるものが抜けた節から作ります。クロージャの引数 ``Gap`` が、抜けた場所です。

```swift
What { thing in
  She {
    PickUp {
      thing
    }
  }
}
.tense(.past)
// → What did she pick up?

Who { person in
  person {
    PickUp {
      It()
    }
  }
}
.tense(.past)
// → Who picked it up?
```

```swift
What { _ in
  She {
    PickUp {
      It()
    }
  }
}
// error: 節に空いた場所がありません
```

### 疑問文を、文の中に入れる

know や wonder の `{ }` に疑問文を入れると、間接疑問文（``IndirectQuestion``）になります。書くものは同じ疑問文で、語順だけが平叙文に戻ります。do も使いません。

```swift
What { thing in
  She {
    Buy {
      thing
    }
  }
}
.tense(.past)
// → What did she buy?

I {
  Know {
    What { thing in
      She {
        Buy {
          thing
        }
      }
    }
    .tense(.past)
  }
}
// → I know what she bought.
```

Yes / No で答える疑問文には、whether（〜かどうか）が付きます。

```swift
She {
  Wonder {
    He {
      Come()
    }
    .question()
    .modal(.can)
  }
}
// → She wonders whether he can come.
```

ask は、相手と疑問文を並べられます。外側の過去形は、中の疑問文にも届きます。

```swift
She {
  Ask {
    He()
    What { thing in
      They {
        Want {
          thing
        }
      }
    }
  }
}
.tense(.past)
// → She asked him what they wanted.
```

疑問文を取れるかは、動詞ごとの性質（``TakesQuestion``）です。物を目的語に取れるかとは別なので、wonder は疑問文だけ、like は物だけを取ります。

```swift
I {
  Wonder {
    The {
      Phone()
    }
  }
}
// error: wonder は自動詞です。後ろに来るのは問いです。物を続けるときは .about { … } と書きます

I {
  Like {
    What { thing in
      She {
        Buy {
          thing
        }
      }
    }
    .tense(.past)
  }
}
// error: like は間接疑問文を取りません
```

I like what she bought. は正しい英文ですが、この what は「買ったもの」という意味で、疑問詞ではありません。「何を買ったか」と訳せるなら間接疑問文、「買ったもの」と訳せるなら、このwhatです。このwhatは、まだ書けません。

### 中は同じ、外での働きが違う

関係代名詞の節と間接疑問文は、どちらも中に空いた場所があります。

| | 中 | 外での働き | 型 |
|---|---|---|---|
| the phone **that she bought** | she bought ▢ | 名詞を説明する | ``RelativeClause``: ``Clause``, ``Adjectival`` |
| I know **what she bought** | she bought ▢ | know の目的語になる | ``IndirectQuestion``: ``Clause``, ``Nominal`` |

```swift
I {
  Like {
    The {
      Phone()
    }
    .that { phone in
      She {
        Buy {
          phone
        }
      }
      .tense(.past)
    }
  }
}
// → I like the phone that she bought.
```

### 重文は、文と文をつなぐ

``CompoundSentence`` の前と後ろは、どちらも独立節です。疑問文は最後にだけ置けます。

```swift
She {
  Be {
    Busy()
  }
}
.but {
  He {
    Come()
  }
  .modal(.can)
}
// → She is busy, but he can come.
```

```swift
Buy {
  Gift().plural()
}
.but {
  She {
    Be {
      Busy()
    }
  }
}
// error: but や and でつなぐのは、主語のある文どうしです

She {
  Go()
}
.question()
.but {
  He {
    Be {
      Busy()
    }
  }
}
// error: 疑問文の後ろに文はつなげません
```

## Topics

### 文

- ``Sentence``
- ``Statement``
- ``CompoundSentence``

### 疑問文

- ``Question``
- ``QuestionKind``
- ``YesNo``
- ``WhatWord``
- ``WhoWord``
- ``What(_:)``
- ``Who(_:)``
- ``IndirectQuestion``
