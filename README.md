# swift-english-builder

英語の文法を、Swiftの型を通して感覚的に学ぶためのパッケージです。モジュール名は `SentenceKit` です。

文の構造をSwiftUIのmodifierのように書くと、正しい英文と「どの単語がどこにかかるか」の木が出ます。文法に合わない文は、コンパイルできません。

```swift
import SentenceKit

let sentence = PickUp(
  subject: she,
  object: phone
    .the()
    .old()
    .that { phone in
      Leave(subject: he, object: phone)
        .tense(.past)
        .on(table.the())
    }
)
.tense(.past)
.manner(.quickly)
.render()

print(sentence.text)
print(sentence.tree.treeDescription)
```

```
She quickly picked up the old phone that he left on the table.

picked up  … 文の中心
├─ She  … picked up の主語
├─ quickly  … どのように picked up か
└─ phone  … picked up の目的語
   ├─ the  … phone を限定する
   ├─ old  … どんな phone か
   └─ left  … どの phone かを説明する節
      ├─ that  … left の目的語（＝phone）
      ├─ he  … left の主語
      └─ on  … left にかかる前置詞句
         └─ table  … on の目的語
            └─ the  … table を限定する
```

## 型を読むと、文法が分かる

動詞の使い方は、準拠しているprotocolに表れます。

```swift
public enum EatVerb: IntransitiveVerb, TransitiveVerb { … }   // 自動詞でも他動詞でもある
public enum LikeVerb: TransitiveVerb { … }                    // 目的語が必ず要る
public enum GiveVerb: GiveTypeVerb { … }                      // 目的語を2つ取れて、to で書き換えられる
```

間違えると、理由がコンパイルエラーに出ます。

```swift
Buy(subject: she, object: phone)
// 可算名詞の単数には a / the / my などが必要です

Listen(subject: she, object: music)
// listen は自動詞です。「〜を聞く」は listen to … で、to: に書きます

phone.the().that { _ in Leave(subject: he, object: it) }
// 節に空いた場所がありません。the phone that he left it のように、二重に書いていませんか
```

規則の一覧は [文法の目次](Sources/SentenceKit/SentenceKit.docc/SentenceKit.md) にあります。規則ごとに、表している型、弾かれる例、出典、型にしていないことを書いています。Xcodeでは、Build Documentationでも読めます。

## 5文型

```swift
Sleep(subject: she)                                          // SV    She sleeps.
Look(subject: she, complement: .happy)                       // SVC   She looks happy.
Like(subject: she, object: music)                            // SVO   She likes music.
Give(subject: she, indirectObject: he, directObject: book.a())  // SVOO  She gives him a book.
Make(subject: she, object: he, complement: .happy)           // SVOC  She makes him happy.
```

同じ英文でも、構造が違えば木が変わります。

```swift
Make(subject: she, indirectObject: he, directObject: teacher.a())  // 彼に先生を作る
Make(subject: she, object: he, complement: teacher.a())            // 彼を先生にする
// どちらも She makes him a teacher.

See(subject: I, object: man.the()).in(room.the())   // in は see にかかる
See(subject: I, object: man.the().in(room.the()))   // in は man にかかる
// どちらも I see the man in the room.
```

## SwiftUIとの対応

| SwiftUI | SentenceKit |
|---|---|
| `View` | `Clause`（節）と `NounPhrase`（名詞句） |
| `init` の引数 | ないと文が壊れるもの。主語、目的語、補語 |
| modifier | 外しても文が成り立つもの。形容詞、副詞、前置詞句、関係代名詞の節 |
| `EnvironmentValues` | 時制、否定、疑問、数、格。内側のmodifierが勝つのも同じ |
| `body` | 自分の部品を `body` で組み立てられる |

外側の `.tense(.past)` は、関係代名詞の節にも届きます。節に自分の `.tense` があれば、そちらが勝ちます。

## 単語を足す

名詞、形容詞、副詞は値です。動詞は、取れる形の組み合わせが1語ごとに違うので、型です。

```swift
let keyboard = CountableNoun<Thing>("keyboard")
let engineer = CountableNoun<Person>("engineer")
let advice = UncountableNoun("advice")

enum DrinkVerb: IntransitiveVerb, TransitiveVerb { static let forms = VerbForms("drink", past: "drank") }
typealias Drink<S: Saturation> = VerbClause<DrinkVerb, S>
```

最初から入っている単語は [Vocabulary](Sources/SentenceKit/Vocabulary) に、1語1行でまとめています。

`phone` などはグローバルな定数です。同じ名前の変数を作ると隠れるので、そのときは `SentenceKit.phone` と書きます。

## アプリで使う

`render()` は `Rendering` を返します。`Codable` なので、JSONで渡すこともできます。

```swift
let token = sentence.tokens[4]               // "the"
sentence.text                                // 文全体。token.range はこの中の位置
sentence.head(of: token)?.text               // "phone"（かかる先）
sentence.node(containing: token)?.role       // .determiner
```

`picked … up` のように離れた動詞も、1つのノードになります。省略した関係代名詞は、`tokenIDs` が空のノードとして木に残ります。

## まだできないこと

- 未来、進行形、完了形、助動詞、受け身、命令文、比較、接続詞、所有の 's
- When / Where / Why / How の疑問文、whose、on which の形
- `picked the phone up` の語順
- 英文からこのコードを作る、逆方向の変換

## 確かめ方

```sh
swift test
swift build && Scripts/check-rejected.sh   # 間違った文が、想定した理由で弾かれるか
```

Swift 6.0以降が必要です。Appleのフレームワークには依存していません。
