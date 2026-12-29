# 第7章 時制と助動詞

時制、助動詞、完了、否定は、動詞の形を変えます。文に足す部品ではなく、動詞の性質です。

## Overview

副詞は述語に足しますが、時制は節の型（``SubjectPredicate``）の先頭に入り、節全体にかかります。``Tense`` は、語でも句でもないので ``Constituent`` ではありません。

```swift
She {
  Leave()
}
.tense(.past)
// 型: SubjectPredicate<Past<NoTime>, She, VerbFrame<LeaveVerb, SV, Subjectless>, Affirmative, SimpleAspect, Complete>
```

### 先頭の1語だけが、時制を持つ

動詞のまとまりは、助動詞、have、動詞の順に並びます。時制を持つのは、先頭の1語です。

```swift
She {
  Buy {
    It()
  }
}
.tense(.past)
// → She bought it.

She {
  Buy {
    It()
  }
}
.perfect()
.tense(.past)
// → She had bought it.

She {
  Buy {
    It()
  }
}
.perfect()
.modal(.could)
// → She could have bought it.
```

だから、時制か助動詞のどちらかを、1回だけ付けられます。まだ決めていない節の先頭は ``UnstatedTense`` で、付けるとそこが置き換わります。

```swift
She {
  Go()
}
.modal(.can)
.tense(.past)
// error: 助動詞の後ろは原形です

She {
  Go()
}
.modal(.will)
.modal(.can)
// error: 助動詞は1つの節に1つだけです

She {
  Go()
}
.tense(.present)
.tense(.past)
// error: 時制は1つの節に1回だけ付けます
```

### ドットは、型の短い書き方

`.past` は `Past()` を、`.can` は `Can()` を短く書いたものです。型の名前で書いても、同じ型になります。

```swift
She {
  Leave()
}
.tense(Past())
// 型: SubjectPredicate<Past<NoTime>, She, VerbFrame<LeaveVerb, SV, Subjectless>, Affirmative, SimpleAspect, Complete>

She {
  Leave()
}
.tense(.past(.yesterday))
// → She left yesterday.

She {
  Leave()
}
.tense(
  .past {
    Last {
      Night()
    }
  }
)
// → She left last night.

She {
  Buy {
    It()
  }
}
.modal(.can)
.question()
// → Can she buy it?
```

```swift
She {
  Work()
}
.tense(.present(.yesterday))
// error: yesterday は過去形と一緒に使います
```

ほかの語のドットは <doc:Words> にあります。

### 時を表す語は、時制と一緒に渡す

yesterday は過去形とだけ使います。現在完了とも使えません。

```swift
She {
  Go()
}
.place(.home)
.tense(.past(.yesterday))
// → She went home yesterday.

She {
  Work()
}
.tense(
  .present {
    Every {
      Day()
    }
  }
)
// → She works every day.
```

every day は語ではなく、限定詞と名詞からできた名詞句です。時を表す名詞（``RefersToTime``）に every、last、this が付くと、前置詞なしで副詞の働きもします。学校文法では、副詞的目的格と呼びます。

```swift
She {
  Leave()
}
.tense(
  .past {
    Last {
      Night()
    }
  }
)
// → She left last night.

She {
  Leave()
}
.tense(
  .past {
    This {
      Morning()
    }
  }
)
// → She left this morning.
```

名詞句のままなので、主語にもなれます。

```swift
Last {
  Night()
}
.predicate {
  Be {
    Great()
  }
}
.tense(.past)
// → Last night was great.
```

last が付いた時は、過去形とだけ使います。the が付いた句は、そのままでは副詞の働きをしません。

```swift
She {
  Work()
}
.tense(
  .present {
    Last {
      Night()
    }
  }
)
// error: last が付いた時は、過去形と一緒に使います

She {
  Leave()
}
.tense(
  .past {
    The {
      Night()
    }
  }
)
// error: the が付いた名詞句は、そのままでは時を表す副詞の働きをしません

She {
  Leave()
}
.tense(
  .past {
    Last {
      Day()
    }
  }
)
// error: last day とは言いません
```

```swift
She {
  Go()
}
.tense(.present(.yesterday))
// error: yesterday は過去形と一緒に使います

She {
  Buy {
    It()
  }
}
.perfect()
.tense(.present(.yesterday))
// error: yesterday は過去形と一緒に使います
```

### 否定

否定も完了形も、1つの節に1回だけです。be と助動詞には not をそのまま付け、ほかの動詞には do を足します。どちらかは、ライブラリが選びます。

```swift
She {
  Go()
}
.negative(.contracted)
// → She doesn't go.

She {
  Be {
    Busy()
  }
}
.negative()
// → She is not busy.

She {
  Go()
}
.modal(.can)
.negative()
// → She cannot go.
```

### 時制は、中の節にも届く

文に付けた時制は、関係代名詞の節の中にも届きます。節に自分の時制を付ければ、そちらになります。SwiftUIのEnvironmentと同じ流れ方です。

```swift
She {
  Like {
    The {
      Phone()
    }
    .that { phone in
      He {
        Buy {
          phone
        }
      }
    }
  }
}
.tense(.past)
// → She liked the phone that he bought.

She {
  Like {
    The {
      Phone()
    }
    .that { phone in
      He {
        Buy {
          phone
        }
      }
      .tense(.past)
    }
  }
}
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
- ``RefersToTime``
- ``TimeDeterminer``
- ``TakesLast``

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
