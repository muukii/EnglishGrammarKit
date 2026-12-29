# 付録D 英文と木

`render()` の結果です。英文と、どの語がどの語にかかるかの木が入っています。

## Overview

```swift
let sentence = She {
  Buy {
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
.tense(.past)
.render()

print(sentence.text)
print(sentence.tree.treeDescription)
```

```
She bought a book to read.

bought  … 文の中心
├─ She  … bought の主語
└─ book  … bought の目的語
   ├─ a  … book を限定する
   └─ read  … どんな book かを説明する to 不定詞
      ├─ to  … read を to 不定詞にする
      └─ (book)  … read の目的語（＝book）
```

かっこの付いた語は、英文では言わない語です。

`print(She { … }.render().text)` のように、`print` の中に文を直接書くこともできます。ただし、主語のない動詞句に前置詞の `{ }` を付けた `Sleep().on { … }` だけは、`print` に直接渡せません。`let` で受けてから渡します。

## Topics

### 出力

- ``Rendering``
- ``Token``
- ``SyntaxNode``
- ``Role``
