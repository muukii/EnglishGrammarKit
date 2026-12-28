# 第3章 節

主語と動詞があるまとまりです。主語がなければ、動詞句です。

## Overview

動詞に主語や目的語を渡すと、``VerbFrame`` ができます。主語を渡せば節（``Clause``）、渡さなければ動詞句（``VerbPhrase``）です。

```swift
Buy(subject: She(), object: It())
// 型: VerbFrame<BuyVerb, SVO<She, It>, Complete>

Buy(object: It())
// 型: VerbFrame<BuyVerb, SVO<Unspoken, It>, Subjectless>
```

3つめの `Complete` と `Subjectless` が、必要なものがそろっているかを表す ``Saturation`` です。

### 節は、独立できるものと、できないものに分かれる

| 節 | 状態 | 例 |
|---|---|---|
| 独立節 | ``Independent`` | he left the phone |
| 従属節 | ``Subordinate`` | that he left |

独立節は、それだけで文になれます（<doc:Sentences>）。従属節は、ほかの文の部品です。いま書けるのは、名詞にかかる関係代名詞の節です（<doc:Relatives>）。

### 主語がなければ、文にならない

動詞句は節ではないので、文になれません。時制も助動詞も付けられません。

```swift
Buy(object: Gift().plural()).render()
// error: 主語がないので、文になりません

Buy(object: Gift().plural()).tense(Past())
// error: to 不定詞、動名詞、原形不定詞に時制は付きません

Be(subject: Buy(object: Gift().plural()), complement: Stressful())
// error: 動詞句のままでは、主語や目的語になれません
```

動詞句は、準動詞（<doc:Verbals>）にすると、ほかの文の部品になれます。

```swift
Be(subject: Gerund(Buy(object: Gift().plural())), complement: Stressful())
// → Buying gifts is stressful.
```

### 必要なものは引数、外せるものはmodifier

主語や目的語は、ないと壊れるので `init` に渡します。副詞の働きをするものは、外しても成り立つのでmodifierで付けます。

```swift
PickUp(
  subject: She(),
  object: Phone().the()
).manner(Quickly()).in(Room().the())
// → She quickly picks up the phone in the room.
```

### 名詞の側と、形がそろっている

| 名詞の側 | 動詞の側 | 何をするか |
|---|---|---|
| ``NounHeaded`` | ``VerbHeaded`` | 中心の語でまとめたもの |
| ``NounPhrase`` | ``Clause`` | 完成したまとまり |
| ``DeterminedNoun`` | ``TensedVerb`` | 限定詞、時制を決める |
| ``ModifiedNoun`` | ``ModifiedVerb`` | 外せる説明を足す |

## Topics

### 節と動詞句

- ``Clause``
- ``VerbPhrase``
- ``VerbHeaded``
- ``VerbFrame``
- ``ModifiedVerb``

### 節の状態

- ``Saturation``
- ``HasSubject``
- ``Independent``
- ``Complete``
- ``Subordinate``

### 動詞句の状態

- ``Subjectless``
- ``SubjectlessPerfect``
- ``Nonfinite``
- ``PlainForm``
