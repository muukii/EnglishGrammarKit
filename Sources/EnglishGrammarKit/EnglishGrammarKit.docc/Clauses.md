# 第3章 節

主語と動詞があるまとまりです。主語がなければ、動詞句です。

## Overview

動詞に目的語などを渡すと、動詞句（``VerbPhrase``）ができます。主語に `predicate` で動詞句を続けると、節（``Clause``）になります。文法では、主語に続く動詞句を述語（predicate）と呼びます。

```swift
Buy(object: It())
// 型: VerbFrame<BuyVerb, SVO<It>, Subjectless>

She().predicate(Buy(object: It()))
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

### 書く順とtypeの順

書く順は、書きやすさのためにあります。typeの順は、文法のまとまりのためにあります。だから、同じ文なら、どの順に書いても同じ型になります。

動詞に `subject:` で主語を渡す書き方もあります。型は、主語から書いたときと同じです。

```swift
Buy(subject: She(), object: Phone().a().old()).tense(Past())
// → She bought an old phone.

She().predicate(Buy(object: Phone().old().a())).tense(Past())
// → She bought an old phone.
```

| 書くもの | 型の中の場所 |
|---|---|
| 主語 | 述語の前。動詞に渡しても同じ |
| 時制、助動詞、否定、完了形、疑問文 | 節の決まった場所。どの順に付けても同じ |
| 副詞、前置詞句 | 述語の内側。時制の前に付けても、後に付けても同じ |
| 限定詞 | 形容詞の外側。a [old phone] のまとまりになる |
| 複数形 | 名詞のすぐ外側 |

同じ種類のものを重ねたときだけは、書いた順が型に残ります。`.old().black()` と `.black().old()`、`.manner(…).in(…)` と `.in(…).manner(…)` は、別の型です。英文での形容詞の順番は、どちらで書いても同じになります。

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

Buy(object: Gift().plural()).predicate(Be(complement: Stressful()))
// error: 動詞句のままでは、主語や目的語になれません
```

動詞句は、準動詞（<doc:Verbals>）にすると、ほかの文の部品になれます。

```swift
Gerund(Buy(object: Gift().plural())).predicate(Be(complement: Stressful()))
// → Buying gifts is stressful.
```

### 必要なものは引数、外せるものはmodifier

目的語や補語は、ないと壊れるので動詞の引数に渡します。副詞の働きをするものは、外しても成り立つのでmodifierで付けます。

```swift
She().predicate(PickUp(object: Phone().the()))
  .manner(Quickly())
  .in(Room().the())
// → She quickly picks up the phone in the room.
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
