# 第8章 関係詞節

形は従属節で、形容詞の働きをします。先行詞にあたる場所が、節の中で空きます。

## Overview

``RelativeClause`` は、``Clause`` であり ``Adjectival`` でもあります。

`that` のクロージャが受け取る ``Gap`` は、前の名詞が抜けたあとの場所です。その場所を、節の中でちょうど1回使います。

```swift
She {
  PickUp {
    The {
      Phone()
    }
    .that { phone in
      He {
        Leave {
          phone
        }
      }
    }
  }
}
.tense(.past)
// → She picked up the phone that he left.
```

he left の後ろに目的語がないのは、`left` の目的語が `phone` としてすでに渡されているからです。

```swift
She {
  PickUp {
    The {
      Phone()
    }
    .that { _ in
      He {
        Leave {
          It()
        }
      }
    }
  }
}
// error: 節に空いた場所がありません
```

同じ空いた節でも、疑問詞で始まって名詞の働きをするものは、間接疑問文（``IndirectQuestion``）です。違いは <doc:Sentences> にあります。

### どこが空いたか

| 空いた場所 | 状態 | 例 |
|---|---|---|
| 主語 | ``MissingSubject`` | the man who ▢ left |
| 目的語 | ``MissingObject`` | the phone that he left ▢ |
| 前置詞の目的語 | ``MissingPrepositionObject`` | the table that he left it on ▢ |
| 補語 | ``MissingComplement`` | what it is ▢ |

```swift
I {
  See {
    The {
      Table()
    }
    .that { table in
      He {
        Leave {
          It()
        }
      }
      .tense(.past)
      .on {
        table
      }
    }
  }
}
// → I see the table that he left it on.
```

### 省略できるのは、主語以外

目的語の場所が空いているときは、関係代名詞を省略できます。主語のときは省略できません。

```swift
I {
  See {
    The {
      Phone()
    }
    .that(.omitted) { phone in
      He {
        Leave {
          phone
        }
      }
      .tense(.past)
    }
  }
}
// → I see the phone he left.
```

```swift
I {
  See {
    The {
      Man()
    }
    .that(.omitted) { man in
      man {
        Leave()
      }
      .tense(.past)
    }
  }
}
// error: 主格の関係代名詞は省略できません
```

### who は人、which は物

```swift
I {
  See {
    The {
      Man()
    }
    .who { man in
      man {
        Leave()
      }
      .tense(.past)
    }
  }
}
// → I see the man who left.
```

```swift
I {
  See {
    The {
      Phone()
    }
    .who { phone in
      He {
        Leave {
          phone
        }
      }
    }
  }
}
// error: who は人に使います。物には which か that を使います
```

### 形容詞や限定詞は、節より先に付ける

節は、出来上がった名詞句を説明します。だから、節を付けたあとの名詞句（``DescribedNoun``）には、限定詞も形容詞も付けられません。

```swift
I {
  See {
    The {
      Phone()
    }
    .that { phone in
      He {
        Leave {
          phone
        }
      }
    }
    .old()
  }
}
// error: 形容詞は、that の節や to 不定詞より先に付けます
```

### 節の中に節を入れる

``Gap`` は、どの名詞の場所かを型で覚えています。外側の名詞の場所を、内側の節で使うとコンパイルできません。

```swift
I {
  See {
    The {
      Man()
    }
    .who { man in
      man {
        Buy {
          The {
            Phone()
          }
          .that { phone in
            She {
              Leave {
                phone
              }
            }
          }
        }
      }
    }
  }
}
.tense(.past)
// → I saw the man who bought the phone that she left.
```

```swift
I {
  See {
    The {
      Man()
    }
    .who { man in
      She {
        Buy {
          The {
            Phone()
          }
          .that { phone in
            man {
              Leave()
            }
          }
        }
      }
    }
  }
}
// error: この節では、外側の名詞の空いた場所を使っています
```

## Topics

### 関係詞節

- ``RelativeClause``
- ``DescribedNoun``
- ``Described``
- ``RelativePronoun``
- ``RelativeThat``
- ``RelativeWho``
- ``RelativeWhich``
- ``OmittedPronoun``

### 空いた場所

- ``Gap``
- ``Antecedent``
- ``Incomplete``
- ``MissingSubject``
- ``MissingObject``
- ``MissingPrepositionObject``
- ``MissingComplement``

### 規則

- ``AllowsOmittedPronoun``
- ``TakesWho``
- ``TakesWhich``
- ``StrandedPreposition``
