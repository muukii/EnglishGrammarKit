# 第10章 程度と比較

形容詞と副詞に、「どのくらい」を足す形です。as soon as possible も、この章の部品だけで組み立てます。

## Overview

「とても速く」「同じくらい速く」の中心は、どちらも「速く」です。英語でも同じで、very や as は、中心の語にかかる程度の語です。

| 語 | 型 | 例 |
|---|---|---|
| very | ``Very`` | **very** quickly |
| as | ``As`` | **as** quickly |

程度の語は ``DegreeWord`` で、``Gradable`` な形容詞か副詞にだけ、1つ付きます。`.degree { }` の中に書きます。

```swift
He {
  Run()
}
.adverb {
  Quickly()
}
// → He runs quickly.

He {
  Run()
}
.adverb {
  Quickly().degree {
    Very()
  }
}
// → He runs very quickly.

He {
  Run()
}
.adverb {
  Quickly().degree {
    As()
  }
}
// → He runs as quickly.
```

最後の文は、だれと比べているかが、前の話で分かるときの言い方です。

```swift
He {
  Be {
    Married().degree {
      Very()
    }
  }
}
// error: この形容詞には程度がない

He {
  Run()
}
.adverb {
  Quickly().degree {
    As()
  }
  .degree {
    Very()
  }
}
// error: 程度の語は1つだけです
```

### 程度が付いても、働きは変わらない

程度が付いた語は ``Graded`` です。中心が副詞なら副詞の働き、形容詞なら形容詞の働きをします。長くなっても、入る場所は同じです。

```swift
He {
  Be {
    Tall().degree {
      Very()
    }
  }
}
// → He is very tall.

She {
  Buy {
    A {
      Phone().adjective {
        Old().degree {
          Very()
        }
      }
    }
  }
}
.tense(.past)
// → She bought a very old phone.
```

```swift
He {
  Run()
}
.adverb {
  Tall().degree {
    Very()
  }
}
// error: 形容詞は動詞にかかりません
```

`.adverb { }` は、副詞を文に付けるドットです。英文には何も足しません。語の位置は、副詞の種類で決まります。様子を表す副詞は文の終わりに入ります。動詞の前に置きたいときは、`.manner(.quickly)` と書きます。

### as … as は、2つの違う語

同じ as でも、仕事が違います。

- **1つめ:** 「同じくらい」。very と同じ場所に入る、程度の語です（``As``）。
- **2つめ:** 「何と同じくらいか」の節をつなぐ語です（``ComparisonClause``）。

節を連れてくるのは1つめの as なので、`As { }` の中に節を書きます。very は節を取れません。

```swift
He {
  Run()
}
.adverb {
  Quickly().degree {
    As {
      She {
        Run()
      }
    }
  }
}
// → He runs as quickly as she runs.
```

```swift
He {
  Run()
}
.adverb {
  Quickly().degree {
    Very {
      She {
        Run()
      }
    }
  }
}
// error: very は、比べる節を取れません
```

``ComparisonClause`` は、関係代名詞の節（``RelativeClause``）と同じ従属節です。that が節を名詞につなぐように、2つめの as が節を1つめの as につなぎます。

### 同じ部分は省ける

比べる節には、文と同じ言葉がよく出てきます。同じ部分は言わずに済ませます。

助動詞で終えると、後ろの動詞句が省かれます。

```swift
He {
  Run()
}
.adverb {
  Quickly().degree {
    As {
      He {
        Can()
      }
    }
  }
}
// → He runs as quickly as he can.
```

be で終えると、後ろの補語が省かれます。

```swift
He {
  Be {
    Tall().degree {
      As {
        She {
          Be()
        }
      }
    }
  }
}
// → He is as tall as she is.
```

省いた語は、英文には出ませんが、木には残ります。he can の後ろには run が、she is の後ろには tall があります。省いた節だけでは、何を省いたか分からないので、文にはなりません（``Elliptical``）。

```swift
He {
  Can()
}
.render()
// error: 省いた部分が何か分からない
```

### as soon as possible の組み立て

もとの形は as soon as **it is** possible です。it は形式主語で、本当の主語は、文の動詞と同じ to 不定詞です。

```swift
She {
  Reply()
}
.adverb {
  Soon().degree {
    As {
      FormalIt {
        Be {
          Possible()
          ToInfinitive {
            Reply()
          }
        }
      }
    }
  }
}
// → She replies as soon as it is possible to reply.
```

文の動詞と同じなので、to reply は省けます。省いたことは ``OmittedToInfinitive`` と書きます。

```swift
She {
  Reply()
}
.adverb {
  Soon().degree {
    As {
      FormalIt {
        Be {
          Possible()
          OmittedToInfinitive()
        }
      }
    }
  }
}
// → She replies as soon as it is possible.
```

さらに、主語と be も省けます。

```swift
She {
  Reply()
}
.adverb {
  Soon().degree {
    As {
      FormalIt {
        Be {
          Possible()
          OmittedToInfinitive()
        }
      }
      .subjectAndBe(.omitted)
    }
  }
}
// → She replies as soon as possible.
```

形容詞だけを書いても、同じ型になります。

```swift
She {
  Reply()
}
.adverb {
  Soon().degree {
    As {
      Possible()
    }
  }
}
// → She replies as soon as possible.
```

部品を入れ替えると、同じ文法の別の文になります。

```swift
She {
  Reply()
}
.adverb {
  Quickly().degree {
    As {
      Possible()
    }
  }
}
.modal(.should)
// → She should reply as quickly as possible.

She {
  Reply()
}
.adverb {
  Soon().degree {
    As {
      She {
        Can()
      }
    }
  }
}
.modal(.will)
// → She will reply as soon as she can.
```

形容詞だけを残せるのは、できるかどうかや必要かどうかを言うものです（``DescribesPossibility``）。

```swift
She {
  Reply()
}
.adverb {
  Soon().degree {
    As {
      Happy()
    }
  }
}
// error: it is を省いて形容詞だけを残せるのは
```

### 決まり文句は、部品にしない

このパッケージに、as soon as possible という1つの部品はありません。every day や last night も、限定詞と名詞から組み立てます。決まり文句が文法の上でどう成り立っているかを、組み立てで見せるためです。名前を付けたいときは、組み立てたものに付けます。

## Topics

### 程度

- ``Gradable``
- ``DegreeWord``
- ``Graded``
- ``Very``
- ``AdjectivePhrase``
- ``TimeAdverb``

### 比べる

- ``As``
- ``ComparisonStandard``
- ``UnstatedStandard``
- ``ComparisonClause``
- ``DescribesPossibility``

### 省略

- ``Elliptical``
- ``Omission``
- ``EndsWithModal``
- ``OmittedVerb``
- ``OmittedVerbPhrase``
- ``OmittedComplement``
- ``OmittedToInfinitive``
- ``ItIs``
- ``ReducedClause``

### 省略した節の状態

- ``OmitsVerbPhrase``
- ``OmitsComplement``
- ``OmitsRealSubject``
- ``ReducedState``
- ``SubjectlessOmittingVerbPhrase``
- ``SubjectlessOmittingComplement``
- ``SubjectlessOmittingRealSubject``
