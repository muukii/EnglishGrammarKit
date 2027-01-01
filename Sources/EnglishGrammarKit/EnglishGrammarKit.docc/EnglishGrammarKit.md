# ``EnglishGrammarKit``

Swiftの型で読む、英語の文法書です。

## Overview

このパッケージでは、文法の規則がprotocolに、単語が型になっています。文法に合わない文は、コンパイルできません。コンパイルエラーは、どの規則に反したかの説明です。

```swift
She {
  Buy {
    A {
      Phone().old()
    }
  }
}
.tense(.past)
// → She bought an old phone.
```

`{ }` の中は、ないと成り立たない部品です。ドットは、外せる修飾語と、時制や否定です。

```swift
She {
  Buy {
    Phone().old()
  }
}
// error: 可算名詞の単数には a / the / my などが必要です
```

### 2つの問い

文法書は、文の部品に2つの問いを立てます。このパッケージのprotocolも、その2つに分かれています。

1つめは、それは何か。大きさの順に4つです。

| protocol | 何か | 例 |
|---|---|---|
| ``Word`` | 語 | phone, buy, old |
| ``Phrase`` | 句 | the old phone, on the table |
| ``Clause`` | 節 | he left the phone |
| ``Sentence`` | 文 | He left the phone. |

2つめは、どう働くか。4つの働きがあります。

| protocol | 働き | 例 |
|---|---|---|
| ``Nominal`` | 名詞の働き。主語や目的語になる | **Buying gifts** is stressful. |
| ``Adjectival`` | 形容詞の働き。名詞にかかる | a book **to read** |
| ``Adverbial`` | 副詞の働き。動詞にかかる | She came **to see him**. |
| ``Complement`` | 補語になる | She is **a teacher**. |

2つを合わせると、型の宣言がそのまま文法の説明になります。

```
struct ToInfinitive: VerbalPhrase, Nominal, Adjectival, Adverbial, Complement
```

to 不定詞は、形は句で、名詞的用法、形容詞的用法、副詞的用法があり、補語にもなる、と読めます。各ページの Conforms To にも、同じ一覧が出ます。

### 読み方

- 章は、小さい部品から大きい部品へ進みます。
- 各章は、説明、正しい例、間違った例の順です。間違った例の `// error:` は、コンパイラが実際に出す文です。
- 本の中の例は、どれもコンパイルして確かめています。
- protocolのページを開くと、準拠している型の一覧があります。それが、その働きをするものの一覧です。
- 型のページの終わりに、その用語がどこから来たかと、出典があります。文法書にない名前には、このパッケージの名前だと書いています。

書いた文は、まるごと1つの型になります。`render()` を呼ぶと、英文と、どの語がどこにかかるかの木が出ます。

## Topics

### 部品

- <doc:Words>
- <doc:Phrases>
- <doc:Clauses>
- <doc:Sentences>

### 働きと組み立て

- <doc:Functions>
- <doc:Patterns>
- <doc:TenseAndAuxiliaries>
- <doc:Relatives>
- <doc:Verbals>
- <doc:Degree>

### 付録

- <doc:Rules>
- <doc:Sources>
- <doc:Vocabulary>
- <doc:Output>
- <doc:DictionaryLabels>
