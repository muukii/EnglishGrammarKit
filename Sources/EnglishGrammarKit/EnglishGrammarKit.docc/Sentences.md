# 第4章 文

言い切れるまとまりです。`render()` で英文と木にできます。

## Overview

独立節は、それだけで文です。だから、そろった節は ``Clause`` であり、``Sentence`` でもあります。

| 文 | 作り方 | 例 |
|---|---|---|
| 単文 | 独立節が1つ | He left. |
| 重文 | 独立節を and や but でつなぐ | He left, but she came. |
| 複文 | 節の中に従属節が入る | I like the phone that he left. |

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
