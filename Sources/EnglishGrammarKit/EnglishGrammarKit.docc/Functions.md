# 第5章 4つの働き

同じ部品でも、置いた場所で働きが変わります。できる働きは、型が準拠しているprotocolで分かります。

## Overview

| | ``Nominal`` 名詞 | ``Adjectival`` 形容詞 | ``Adverbial`` 副詞 | ``Complement`` 補語 |
|---|---|---|---|---|
| ``NounPhrase`` | ○ | | | ○ |
| ``AttributiveAdjective`` | | ○ | | ○ |
| ``Adjective`` | | | | ○ |
| ``Adverb`` | | | ○ | |
| ``PrepositionalPhrase`` | | ○ | ○ | |
| ``RelativeClause`` | | ○ | | |
| ``IndirectQuestion`` | ○ | | | |
| ``Gerund`` | ○ | | | ○ |
| ``ToInfinitive`` | ○ | ○ | ○ | ○ |
| ``BareInfinitive`` | | | | ○ |

この表は、型の宣言から読み取れます。逆に、``Nominal`` のページを開くと、名詞の働きをするものの一覧が見られます。

### 名詞の働き

主語や目的語になります。名詞句だけでなく、動名詞や to 不定詞も主語になれます。

```swift
The {
  Movie()
}
.predicate {
  Be {
    Great()
  }
}
// → The movie is great.

Gerund {
  Watch {
    Movie().plural()
  }
}
.predicate {
  Be {
    Great()
  }
}
// → Watching movies is great.

ToInfinitive {
  See {
    She()
  }
}
.predicate {
  Be {
    Great()
  }
}
// → To see her is great.
```

語としては名詞でも、限定詞のない phone には、まだこの働きがありません。

```swift
Phone {
  Be {
    Old()
  }
}
// error: 可算名詞の単数には a / the / my などが必要です
```

### 形容詞の働き

名詞にかかります。1語なら前から、句や節なら後ろからです。

```swift
She {
  Read {
    The {
      Book().old()
    }
  }
}
// → She reads the old book.

She {
  Read {
    The {
      Book()
    }
    .on {
      The {
        Table()
      }
    }
  }
}
// → She reads the book on the table.

She {
  Read {
    The {
      Book()
    }
    .that { book in
      He {
        Buy {
          book
        }
      }
    }
  }
}
// → She reads the book that he buys.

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
```

### 副詞の働き

動詞にかかります。外しても、文は成り立ちます。

```swift
She {
  Come()
}
.manner(.quietly)
// → She quietly comes.

She {
  Come()
}
.with {
  He()
}
// → She comes with him.

She {
  Come()
}
.purpose {
  See {
    He()
  }
}
// → She comes to see him.

She {
  Come()
}
.tense(
  .past {
    Last {
      Night()
    }
  }
)
// → She came last night.
```

### 補語

主語か目的語が、何であるか、どうであるかを説明します。副詞は補語になりません。

```swift
She {
  Be {
    A {
      Teacher()
    }
  }
}
// → She is a teacher.

She {
  Make {
    He()
    Happy()
  }
}
// → She makes him happy.

The {
  Problem()
}
.predicate {
  Be {
    ToInfinitive {
      Buy {
        A {
          Gift()
        }
      }
    }
  }
}
// → The problem is to buy a gift.
```

## Topics

### 働き

- ``Nominal``
- ``Adjectival``
- ``Adverbial``
- ``Complement``
- ``PrepositionObject``
