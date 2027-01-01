# 第3章 節

主語と動詞があるまとまりです。主語がなければ、動詞句です。

## Overview

動詞の `{ }` に目的語などを書くと、動詞句（``VerbPhrase``）ができます。主語の `{ }` に動詞句を書くと、節（``Clause``）になります。文法では、主語に続く動詞句を述語（predicate）と呼びます。

```swift
Buy {
  It()
}
// 型: VerbFrame<BuyVerb, SVO<It>, Subjectless>

She {
  Buy {
    It()
  }
}
// 型: SubjectPredicate<UnstatedTense, She, VerbFrame<BuyVerb, SVO<It>, Subjectless>, Affirmative, SimpleAspect, Complete>
```

最後の `Subjectless` と `Complete` が、必要なものがそろっているかを表す ``Saturation`` です。

### 節の型は、主語と述語の順に読む

節の型 ``SubjectPredicate`` には、6つの場所があります。

| 場所 | 上の例 | 何か |
|---|---|---|
| ``Finiteness`` | `UnstatedTense` | 時制か助動詞。節全体にかかるので、先頭にある |
| 主語 | `She` | ``SubjectPosition`` |
| 述語 | `VerbFrame<BuyVerb, …>` | 動詞句。副詞の働きをするものも、ここに入る |
| ``Polarity`` | `Affirmative` | 肯定か否定か |
| ``Aspect`` | `SimpleAspect` | 完了形かどうか |
| ``Saturation`` | `Complete` | そろっているか |

### 必要なものは { } の中、外せるものはドット

中心の語が必要とするものは、その語の `{ }` の中に書きます。主語には述語、動詞には目的語や補語、限定詞には名詞です。外しても成り立つ副詞や前置詞句、文全体にかかる時制や否定は、外にドットで付けます。前置詞のドットも、必要な目的語を `{ }` の中に書きます。

```swift
She {
  PickUp {
    The {
      Phone()
    }
  }
}
.manner(.quickly)
.in {
  The {
    Room()
  }
}
// → She quickly picks up the phone in the room.
```

文の構造が、そのまま字下げになります。2つ必要な動詞には、英語の語順で2つ並べます。

```swift
She {
  Give {
    He()
    A {
      Gift()
    }
  }
}
.tense(.past)
// → She gave him a gift.
```

主語や動詞のすぐ後ろに `{ }` だけでは書けない所が、2つあります。

- **主語が名詞句のとき:** Swiftでは `The { … }` のすぐ後ろに `{ }` を続けられないので、`.predicate { … }` で述語を続けます。
- **makeに名詞が2つ並ぶとき:** make him a teacher は「彼に先生を作る」とも「彼を先生にする」とも読めます。どちらかは `indirectObject:directObject:` か `object:complement:` で書き分けます。部品に名前を付けるのは、ここだけです。

```swift
The {
  Phone()
}
.predicate {
  Be {
    Old()
  }
}
// → The phone is old.

The {
  Man()
}
.who { man in
  man {
    Leave()
  }
}
.predicate {
  Buy {
    A {
      Gift()
    }
  }
}
.tense(.past)
// → The man who left bought a gift.

She {
  Make(
    object: .he,
    complement: A {
      Teacher()
    }
  )
}
// → She makes him a teacher.
```

```swift
She {
  Make {
    He()
    A {
      Teacher()
    }
  }
}
// error: 名詞が2つ並ぶと、SVOO（彼に先生を作る）か SVOC（彼を先生にする）か決まりません
```

### 書く順とtypeの順

書く順は、書きやすさのためにあります。typeの順は、文法のまとまりのためにあります。だから、同じ文なら、どの順に書いても同じ型になります。

次の2つは、限定詞と形容詞、時制と副詞の順が違うだけで、同じ型です。

```swift
She {
  Buy {
    A {
      Phone().old()
    }
  }
}
.tense(.past)
.manner(.quickly)
// → She quickly bought an old phone.

She {
  Buy {
    A {
      Phone()
    }
    .old()
  }
}
.manner(.quickly)
.tense(.past)
// → She quickly bought an old phone.
```

| 書くもの | 型の中の場所 |
|---|---|
| 主語 | 述語の前 |
| 時制、助動詞、否定、完了形、疑問文 | 節の決まった場所。どの順に付けても同じ |
| 副詞、前置詞句 | 述語の内側。時制の前に付けても、後に付けても同じ |
| 限定詞 | 形容詞の外側。a [old phone] のまとまりになる |
| 複数形 | 名詞のすぐ外側 |

同じ種類のものを重ねたときだけは、書いた順が型に残ります。`.old().black()` と `.black().old()`、`.manner(…).in(…)` と `.in(…).manner(…)` は、別の型です。英文での形容詞の順番は、どちらで書いても同じになります。

### 節は、独立できるものと、できないものに分かれる

| 節 | 状態 | 例 |
|---|---|---|
| 独立節 | ``Independent`` | he left the phone |
| 従属節 | ``Subordinate`` | that he left, what he left |

独立節は、それだけで文になれます（<doc:Sentences>）。従属節は、ほかの文の部品です。いま書けるのは、名詞にかかる関係代名詞の節（<doc:Relatives>）と、名詞の働きをする間接疑問文（<doc:Sentences>）です。

### 主語がなければ、文にならない

動詞句は節ではないので、文になれません。時制も助動詞も付けられません。

```swift
Buy {
  Gift().plural()
}
.render()
// error: 主語がないので、文になりません

Buy {
  Gift().plural()
}
.tense(.past)
// error: to 不定詞、動名詞、原形不定詞に時制は付きません

Buy {
  Gift().plural()
}
.predicate {
  Be {
    Stressful()
  }
}
// error: 動詞句のままでは、主語や目的語になれません
```

動詞句は、準動詞（<doc:Verbals>）にすると、ほかの文の部品になれます。

```swift
Gerund {
  Buy {
    Gift().plural()
  }
}
.predicate {
  Be {
    Stressful()
  }
}
// → Buying gifts is stressful.
```

### 名詞の側と、形がそろっている

| 名詞の側 | 動詞の側 | 何をするか |
|---|---|---|
| ``NounHeaded`` | ``VerbHeaded`` | 中心の語でまとめたもの |
| ``NounPhrase`` | ``Clause`` | 完成したまとまり |
| ``DeterminedNoun`` | ``SubjectPredicate`` | 限定詞、時制を決める。いちばん外側に入る |
| ``ModifiedNoun`` | ``ModifiedVerb`` | 外せる説明を足す |

## Topics

### 節と動詞句

- ``Clause``
- ``VerbPhrase``
- ``SubjectPredicate``
- ``SubjectPosition``
- ``PlainClause``
- ``VerbHeaded``
- ``VerbFrame``
- ``ModifiedVerb``

### 節の状態

- ``Saturation``
- ``HasSubject``
- ``Independent``
- ``Complete``
- ``Asked``
- ``Subordinate``

### 動詞句の状態

- ``LacksSubject``
- ``Subjectless``
- ``NeedsFormalSubject``
