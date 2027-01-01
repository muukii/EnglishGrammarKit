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
She {
  Want {
    ToInfinitive {
      Buy {
        A {
          Gift()
        }
      }
    }
  }
}
// → She wants to buy a gift.
```

#### 形容詞的用法

名詞に後ろからかかります。関係代名詞の節と同じく、名詞にあたる場所が空きます。空くのは、目的語でも主語でもかまいません。

```swift
She {
  Want {
    A {
      Book()
    }
    .to { book in
      Read {
        book
      }
    }
  }
}
// → She wants a book to read.

She {
  Want {
    A {
      Friend()
    }
    .to { friend in
      friend {
        Help {
          She()
        }
      }
    }
  }
}
// → She wants a friend to help her.
```

#### 副詞的用法

目的を表します。

```swift
She {
  Come()
}
.purpose {
  See {
    He()
  }
}
.tense(.past)
// → She came to see him.
```

#### 間違えると

```swift
She {
  Want {
    A {
      Book()
    }
    .to { _ in
      Read {
        It()
      }
    }
  }
}
// error: 空いた場所がありません

She {
  Go()
}
.purpose {
  Study().modal(.can)
}
// error: to 不定詞や動名詞の中に、助動詞は置けません

She {
  Come()
}
.purpose {
  See {
    He()
  }
  .tense(.past)
}
// error: to 不定詞、動名詞、原形不定詞に時制は付きません
```

### 動名詞

名詞の働きだけをします。前置詞の後ろに動詞を続けるときは、to 不定詞ではなく動名詞です（``PrepositionObject``）。

```swift
She {
  Talk()
}
.about {
  Gerund {
    Buy {
      Gift().plural()
    }
  }
}
// → She talks about buying gifts.
```

```swift
She {
  Talk()
}
.about {
  ToInfinitive {
    Buy {
      Gift().plural()
    }
  }
}
// error: 前置詞の後ろに to 不定詞は置けません。動名詞にします
```

### 動名詞と to 不定詞の、どちらを取るか

目的語にどちらを取るかは、動詞ごとに決まっています。

| 動詞 | protocol | 例 |
|---|---|---|
| enjoy, discuss | ``TakesGerund`` | She enjoys buying gifts. |
| want, help, get | ``TakesToInfinitive`` | She wants to buy a gift. |
| like | 両方 | She likes buying gifts. / She likes to buy gifts. |

```swift
She {
  Enjoy {
    Gerund {
      Buy {
        Gift().plural()
      }
    }
  }
}
// → She enjoys buying gifts.
```

```swift
She {
  Enjoy {
    ToInfinitive {
      Buy {
        Gift().plural()
      }
    }
  }
}
// error: enjoy の後ろの動詞は、to 不定詞ではなく動名詞にします

She {
  Want {
    Gerund {
      Buy {
        A {
          Gift()
        }
      }
    }
  }
}
// error: want の後ろの動詞は、動名詞ではなく to 不定詞にします
```

### 原形不定詞

see や watch、make、help の補語になります。to は付きません。

```swift
She {
  Make {
    He()
    Open {
      The {
        Box()
      }
    }
  }
}
.tense(.past)
// → She made him open the box.
```

```swift
She {
  Watch {
    He()
    Open {
      The {
        Box()
      }
    }
    .perfect()
  }
}
// error: 動詞の後ろに続ける原形は、完了形にしません
```

### help と原形

help の後ろでは、to を付けても付けなくてもかまいません。このように使える動詞は、ほかにほとんどありません。

```swift
She {
  Help {
    Carry {
      The {
        Box()
      }
    }
  }
}
.tense(.past)
// → She helped carry the box.

She {
  Help {
    ToInfinitive {
      Carry {
        The {
          Box()
        }
      }
    }
  }
}
.tense(.past)
// → She helped to carry the box.
```

手伝う相手を書くと、watch him carry it と同じ第5文型の形になります。運ぶのは him です。

```swift
She {
  Help {
    He()
    Carry {
      The {
        Box()
      }
    }
  }
}
.tense(.past)
// → She helped him carry the box.
```

2つの形は、別のprotocolです。help は両方に準拠します。

| 形 | protocol | 動詞 |
|---|---|---|
| help carry it | ``TakesBareInfinitiveObject`` | help |
| help him carry it | ``TakesBareInfinitive`` | help, see, watch, make |

want や like の後ろに、原形は続けられません。

```swift
She {
  Want {
    Go()
  }
}
// error: この動詞のすぐ後ろに、動詞の原形は続けられません
```

### 2つの to

to には、不定詞の to と、前置詞の to があります。後ろに来る形で見分けます。

| | 不定詞の to | 前置詞の to |
|---|---|---|
| 型 | ``ToInfinitive`` | ``To`` |
| 後ろに来るもの | 動詞の原形 | 名詞、動名詞 |
| 例 | want to talk | listen to music |

get は両方を取るので、後ろの形で意味が変わります。

```swift
We {
  Get {
    ToInfinitive {
      Talk()
    }
  }
}
.tense(.past)
// → We got to talk.

We {
  Get {
    To {
      Gerund {
        Talk()
      }
    }
  }
}
.tense(.past)
// → We got to talking.
```

- **get to talk:** 「話す機会があった」です。くだけた言い方です。
- **get to talking:** 「話し始めた」です。これもくだけた言い方で、think や talk でよく使います。

前置詞の to は、get to the city の to と同じです。着く先が、場所の代わりに「話すこと」になっています。

```swift
We {
  Get {
    To {
      The {
        City()
      }
    }
  }
}
.tense(.past)
// → We got to the city.
```

木でも、to の場所が違います。

```
got  … 文の中心
├─ We  … got の主語
└─ talk  … got の目的語
   └─ to  … talk を to 不定詞にする

got  … 文の中心
├─ We  … got の主語
└─ to  … got にかかる前置詞句
   └─ talking  … to の目的語
```

look forward to の後ろが -ing になるのも、この to が前置詞だからです。look forward to the movie と言えるので、前置詞だと分かります。

```swift
She {
  LookForward {
    To {
      Gerund {
        See {
          He()
        }
      }
    }
  }
}
// → She looks forward to seeing him.
```

```swift
She {
  LookForward {
    ToInfinitive {
      See {
        He()
      }
    }
  }
}
// error: look forward to の to は前置詞です
```

get to do の to 不定詞は、want to do と同じく、目的語の場所に入れています。自動詞の使い方に分ける辞書もあります。

### be の後ろの原形

主語の中に do があると、be の後ろでも原形を使えます。

```swift
All().that(.omitted) { all in
  He {
    Do {
      all
    }
  }
  .perfect()
  .tense(.present)
}
.predicate {
  Be {
    Treat {
      You()
    }
    .to {
      A {
        Coffee().serving()
      }
    }
  }
}
.tense(.past)
// → All he has done was treat you to a coffee.
```

骨組みは、ふつうの第2文型 SVC です。主語は all he has done、補語は treat you to a coffee です。

原形が来る理由は、主語の節にあります。he has done ▢ の空いた場所は「すること」で、その中身を be の後ろで言います。だから、do の後ろに来る形と同じ原形になります。型では、``SubjectWithDo`` がこの主語です。

do のない主語では、原形は使えません。

```swift
She {
  Be {
    Treat {
      You()
    }
  }
}
// error: be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです

All().that(.omitted) { all in
  He {
    Like {
      all
    }
  }
}
.predicate {
  Be {
    Treat {
      You()
    }
  }
}
// error: be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです
```

to を付けても正しい文です。

```swift
All().that(.omitted) { all in
  He {
    Do {
      all
    }
  }
  .tense(.past)
}
.predicate {
  Be {
    ToInfinitive {
      Treat {
        You()
      }
    }
  }
}
.tense(.past)
// → All he did was to treat you.
```

He treated you. を2つに割って、言いたい所を後ろに回した形なので、分裂文（cleft sentence）と呼びます。all で始めると「それだけ」という意味が加わります。

この be は、学校文法では主語と補語をつなぐ連結動詞です。疑問文で前に出て wasn't にもなるので、助動詞に分類する文法書もあります。どちらの分類でも、原形が来る理由は be ではなく、主語の do です。

### 形式主語の it

長い主語は後ろに回して、前に ``FormalIt`` を置きます。`It` とは別の型です。評価を表す形容詞だけが使えます（``DescribesAction``）。

```swift
FormalIt {
  Be {
    Great()
    ToInfinitive {
      Watch {
        Movie().plural()
      }
    }
  }
}
// → It is great to watch movies.
```

```swift
FormalIt {
  Be {
    Happy()
    ToInfinitive {
      See {
        You()
      }
    }
  }
}
// error: happy は人の気持ちです
```

## Topics

### 準動詞の句

- ``VerbalPhrase``
- ``ToInfinitive``
- ``Gerund``
- ``BareInfinitive``

### be の後ろの原形

- ``SubjectWithDo``
- ``NeedsSubjectWithDo``

### 動詞の分類

- ``TakesGerund``
- ``TakesToInfinitive``
- ``TakesBareInfinitiveObject``

### 名詞にかかる to 不定詞

- ``IncompleteInfinitive``
- ``SubjectlessMissingObject``

### 主語

- ``FormalIt``
- ``FormalSVC``
- ``TakesFormalSubject``
