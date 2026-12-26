# swift-english-builder

英文の構造をSwiftUIのmodifierのように書くと、正しい英文と「どの単語がどこにかかるか」の木が出てくる、小さなruntimeです。モジュール名は `SentenceKit`（仮）です。

```swift
import SentenceKit

let sentence = PickUp(
  subject: She(),
  object: Phone()
    .the()
    .old()
    .that { phone in
      Leave(subject: He(), object: phone)
        .tense(.past)
        .on(Table().the())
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

## 考え方

| SwiftUI | SentenceKit |
|---|---|
| `View` | `Clause`（動詞のまとまり）と `Nominal`（名詞のまとまり） |
| `init` の引数 | ないと文が壊れるもの。主語と目的語 |
| modifier | 外しても文が成り立つもの。形容詞、副詞、前置詞句、関係代名詞の節 |
| `EnvironmentValues` | 時制、否定、疑問、単数・複数、格。内側のmodifierが勝つのも同じ |
| `body` | 自分の部品を `body` で組み立てられる |

do・does・did、三単現のs、a と an、she と her、形容詞の順番、`picked it up` の語順はruntimeが決めます。

## 書けるもの

```swift
Go(subject: She()).to(School()).render()
// She goes to school.

Go(subject: She()).negative(.contracted).tense(.past).question().render()
// Didn't she go?

What { what in PickUp(subject: She(), object: what) }.tense(.past).render()
// What did she pick up?

Be(subject: Phone().the().that(.omitted) { Leave(subject: He(), object: $0).tense(.past) }, complement: .old).render()
// The phone he left is old.

Be(subject: Student().who { Study(subject: $0) }.plural().the(), complement: .busy).render()
// The students who study are busy.
```

付ける場所が違えば、同じ英文でも木が変わります。

```swift
See(subject: I(), object: Man().the()).in(Room().the()).tense(.past)   // in は saw にかかる
See(subject: I(), object: Man().the().in(Room().the())).tense(.past)   // in は man にかかる
// どちらも I saw the man in the room.
```

## コンパイルできないもの

| コード | 理由 |
|---|---|
| `Buy(subject: She(), object: Phone())` | 単数の可算名詞に a / the / my などがない（`NeedsDeterminer`） |
| `She().old()` | 代名詞に形容詞は付かない |
| `Water().a()` | 不可算名詞に a は付かない |
| `PickUp(subject: She())` | 目的語がない |
| `.that { _ in Leave(subject: He(), object: It()) }` | the phone that he left **it** になる |
| `.that(.omitted) { Leave(subject: $0, object: …) }` | 主格の関係代名詞は省略できない |
| `Phone().the().who { … }` | who は人にしか使えない |
| `.tense(.present(.yesterday))` | 現在形と yesterday は一緒に使えない |

関係代名詞のクロージャが受け取る値は「空いた場所」です。節の中でちょうど1回使わないと、型が合いません。

全部で17例を `Rejected/` に置き、`Scripts/check-rejected.sh` で「想定した理由でコンパイルに失敗すること」を確かめています。

## アプリで使う

`render()` は `Rendering` を返します。`Codable` なので、JSONで渡すこともできます。

```swift
let token = sentence.tokens[4]               // "the"
sentence.text                                // 文全体。token.range はこの中の位置
sentence.head(of: token)?.text               // "phone"（かかる先）
sentence.node(containing: token)?.role       // .determiner
```

`picked … up` のように離れた動詞も、1つのノードになります。省略した関係代名詞は `tokenIDs` が空のノードとして木に残ります。

## 単語を足す

```swift
struct Keyboard: ThingNoun {
  let lexeme = NounLexeme("keyboard")
}

enum DrinkVerb: TransitiveVerb {
  static let lexeme = VerbLexeme("drink", past: "drank")
}
typealias Drink<S: Saturation> = Transitive<DrinkVerb, S>
```

最初から入っている動詞は20個です: be, go, come, sleep, arrive, work, reply, pick up, leave, see, buy, make, give, like, use, watch, read, write, eat, study。

## 時制は関係代名詞の節にも流れる

外側の `.tense(.past)` は、中の節にも届きます。節に自分の `.tense` があれば、そちらが勝ちます。否定、疑問、yesterday などは中に流れません。

```swift
PickUp(subject: She(), object: Phone().the().that { Leave(subject: He(), object: $0) }).tense(.past)
// She picked up the phone that he left.
```

## まだできないこと

- 未来、進行形、完了形、助動詞、受け身、命令文、比較、接続詞、所有の 's
- 目的語を2つ取る形（gave him a book）と、`picked the phone up` の語順
- When / Where / Why / How の疑問文、whose、前置詞ごと前に出す形（on which）
- 意味のおかしさの検出。She picks up the school. も出力します
- be の補語の単数・複数の一致。They are a teacher. も書けます
- 関係代名詞を入れ子にしたとき、内側の節で外側の空いた場所を使う間違いは、外側でも使っているとコンパイルを通ります
- 英文からこのコードを作る逆方向の変換

## 確かめ方

```sh
swift test
Scripts/check-rejected.sh
```

Swift 6.0以降が必要です。Appleのフレームワークには依存していません。
