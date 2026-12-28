# 付録D 英文と木

`render()` の結果です。英文と、どの語がどの語にかかるかの木が入っています。

## Overview

```swift
let sentence = She()
  .predicate(Buy(object: Book().a().to { Read(object: $0) }))
  .tense(Past())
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

## Topics

### 出力

- ``Rendering``
- ``Token``
- ``SyntaxNode``
- ``Role``
