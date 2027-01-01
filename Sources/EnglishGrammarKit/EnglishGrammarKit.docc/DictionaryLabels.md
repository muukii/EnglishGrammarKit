# 付録E 辞書のラベル

英英辞典の `[T]` や `[+ question word]` は、このパッケージのprotocolにほぼ対応します。

## Overview

学習者向けの英英辞典は、単語ごとに、使い方のラベルを付けています。動詞の後ろに何を続けられるかも、ラベルで分かります。このパッケージでは、同じことを準拠するprotocolで表します。

```
wonder  [I]  [+ question word]

struct WonderVerb: IntransitiveVerb, TakesQuestion, TakesAbout
```

辞書で単語を引くと、どのprotocolに準拠させるかを決められます。

### ラベルとprotocol

| ラベル | 辞書での意味 | protocol | 例 | 出典 |
|---|---|---|---|---|
| `[I]` | 自動詞 | ``IntransitiveVerb`` | sleep | 90 |
| `[T]` | 他動詞 | ``TransitiveVerb`` | use | 90 |
| `[L]` | 後ろに名詞か形容詞が来る連結動詞 | ``NominalLinkingVerb`` | become | 未確認 |
| `[L only + adjective]` | 後ろに形容詞だけが来る連結動詞 | ``LinkingVerb`` だけ | look | 未確認 |
| `[+ two objects]` | 目的語を2つ取る | ``DitransitiveVerb`` | give | 90 |
| `[+ obj + noun or adjective]` | 目的語のあとに、名詞か形容詞 | ``ComplexTransitiveVerb`` | make | 未確認 |
| `[+ infinitive without to]` | 後ろに原形不定詞 | ``TakesBareInfinitiveObject`` | help | 未確認 |
| `[+ obj + infinitive without to]` | 目的語のあとに、原形不定詞 | ``TakesBareInfinitive`` | watch | 未確認 |
| `[+ to infinitive]` | 後ろに to 不定詞 | ``TakesToInfinitive`` | want | 未確認 |
| `[+ -ing]` | 後ろに -ing の形 | ``TakesGerund`` | enjoy | 未確認 |
| `[+ question word]` | 後ろに疑問詞 | ``TakesQuestion`` | wonder | 90 |
| `[+ obj + question word]` | 目的語のあとに疑問詞 | ``TakesQuestion`` と ``DitransitiveVerb`` | ask | 未確認 |
| `[C]` | 可算名詞 | ``CountableNoun`` | phone | 90 |
| `[U]` | 不可算名詞 | ``UncountableNoun`` | water | 90 |
| `[after verb]` | 動詞の後ろだけに来る形容詞 | ``AttributiveAdjective`` ではない ``Adjective`` | asleep | 未確認 |

出典の90は、<doc:Sources> の番号です。Cambridge Learner's Dictionary の前付けに載っていたラベルだけに付けました。「未確認」は、ラベルの意味が載ったページを確かめられなかったものです。書き方は、辞書によって違います。

### ラベルがあって、まだ書けない形

- `[+ that clause]`: I know that she left.
- `[+ obj + to infinitive]`: I want her to go. / She helped him to go.
- `[+ obj + ing verb]`: I saw him running.

### 辞書とずれる所

- wonder を、疑問文を取るときだけ他動詞とする辞書もあります（89）。このパッケージは、物を目的語に取れる動詞だけを ``TransitiveVerb`` にしています。
- どの動詞にどのprotocolを付けたかは、辞書のラベルを写したものではありません。辞書で引いたときのラベルと、違うことがあります。
