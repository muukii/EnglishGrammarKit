# EnglishGrammarKit

英語の文法を、Swiftの型を通して感覚的に学ぶためのパッケージです。

型の力で文法を完全に制御できるかを試す、実験的なプロジェクトです。型の名前の短さや、コンパイルの速さよりも、型で文法を守ることを優先します。

文法書の形の説明は、[EnglishGrammarKitの本](https://muukii.github.io/EnglishGrammarKit/)で読めます。

文の構造をSwiftUIのmodifierのように書くと、正しい英文と「どの単語がどこにかかるか」の木が出ます。文法に合わない文は、コンパイルできません。

```swift
import EnglishGrammarKit

let sentence = PickUp(
  subject: She(),
  object: Phone()
    .the()
    .old()
    .that { phone in
      Leave(subject: He(), object: phone)
        .tense(Past())
        .on(Table().the())
    }
)
.tense(Past())
.manner(Quickly())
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

## 文法書のように読む

ドキュメントは、文法書の形で9章に分けています。Xcodeで `Package.swift` を開き、Product > Build Documentationを選ぶと読めます。

本の中の例は、すべてコンパイルして確かめています。間違った例には、コンパイラが実際に出す文を載せています。

## 型を読むと、文法が分かる

protocolは、文法書と同じ2つの問いに分かれています。

```
それは何か                       どう働くか
Constituent                     Nominal      名詞の働き（主語、目的語）
├─ Word      語                 Adjectival   形容詞の働き（名詞にかかる）
├─ Phrase    句                 Adverbial    副詞の働き（動詞にかかる）
├─ Clause    節                 Complement   補語になる
└─ Sentence  文
```

だから、型の宣言が文法の説明になります。

```
struct ToInfinitive<…>: VerbalPhrase, Nominal, Adjectival, Adverbial, Complement   // to 不定詞の3つの用法と補語
struct Gerund<…>:       VerbalPhrase, Nominal, Complement                          // 動名詞は名詞の働き
struct RelativeClause<…>: Clause, Adjectival                                       // 節で、名詞にかかる

enum EatVerb: IntransitiveVerb, TransitiveVerb   // 自動詞でも他動詞でもある
enum GiveVerb: GiveTypeVerb                      // 目的語を2つ取れて、to で書き換えられる
```

`Phone()` は語で、`Phone().the()` は句です。主語や目的語になれるのは句だけなので、冠詞を忘れるとコンパイルできません。間違えると、理由がエラーに出ます。

```swift
Buy(subject: She(), object: Phone())
// error: 可算名詞の単数には a / the / my などが必要です

Buy(subject: She(), object: It()).modal(Can()).tense(Past())
// error: 助動詞の後ろは原形です

Be(subject: FormalIt(), complement: Happy(), to: See(object: You()))
// error: happy は人の気持ちです。it is ではなく I am happy to … とします

Listen(subject: She(), object: Music())
// error: listen は自動詞です。「〜を聞く」は listen to … で、to: に書きます

PickUp(subject: She(), object: Phone().the().that { _ in Leave(subject: He(), object: It()) })
// error: 節に空いた場所がありません。the phone that he left it のように、二重に書いていませんか
```

## 文がまるごと型になる

単語も、限定詞も、時制も、1つずつが型です。文を書くと、書いたことがすべて型に残ります。

```swift
let sentence = Like(subject: She(), object: Phone().the().old()).tense(Past())

print(type(of: sentence))
// TensedVerb<
//   VerbFrame<LikeVerb, SVO<She, ModifiedNoun<DeterminedNoun<Phone, The>, Old>>, Complete>,
//   Past<NoTime>
// >
print(MemoryLayout.size(ofValue: sentence))  // 0
```

値は0バイトです。型のほかには、何も持っていません。`SVO` は文型、`Complete` は「足りないものがない」という意味です。

次の文も書けて、これも0バイトです。

```swift
Be(subject: Gerund(Buy(object: Gift().plural())), complement: Stressful())
  .modal(Can())
  .but(
    Be(
      subject: FormalIt(),
      complement: Great(),
      to: Watch(
        object: Someone(),
        complement: Open(
          object: Gift().a().that(.omitted) { gift in
            Buy(subject: You(), indirectObject: TheySingular(), directObject: gift).perfect(.contracted)
          }
        )
      )
      .purpose(See(object: Reaction().their()))
    )
    .modal(Can())
    .focus(Also())
  )
// → Buying gifts can be stressful, but it can also be great to watch someone open a gift you've bought them to see their reaction.
```

規則の一覧は [付録A](Sources/EnglishGrammarKit/EnglishGrammarKit.docc/Rules.md) にあります。規則ごとに、表している型、弾かれる例、出典、型にしていないことを書いています。

## 5文型

```swift
Sleep(subject: She())                                                 // SV    She sleeps.
Look(subject: She(), complement: Happy())                             // SVC   She looks happy.
Like(subject: She(), object: Music())                                 // SVO   She likes music.
Give(subject: She(), indirectObject: He(), directObject: Book().a())  // SVOO  She gives him a book.
Make(subject: She(), object: He(), complement: Happy())               // SVOC  She makes him happy.
```

同じ英文でも、構造が違えば木が変わります。

```swift
Make(subject: She(), indirectObject: He(), directObject: Teacher().a())  // 彼に先生を作る
Make(subject: She(), object: He(), complement: Teacher().a())            // 彼を先生にする
// どちらも She makes him a teacher.

See(subject: I(), object: Man().the()).in(Room().the())   // in は see にかかる
See(subject: I(), object: Man().the().in(Room().the()))   // in は man にかかる
// どちらも I see the man in the room.
```

## 動詞句と準動詞

`subject:` を書かなければ、動詞句になります。それだけでは文になりませんが、準動詞にすると、ほかの文の部品になります。

```swift
Be(subject: Gerund(Buy(object: Gift().plural())), complement: Stressful())
// → Buying gifts is stressful.

Want(subject: She(), object: ToInfinitive(Buy(object: Gift().plural())))
// → She wants to buy gifts.

Want(subject: She(), object: Book().a().to { Read(object: $0) })
// → She wants a book to read.

Go(subject: She()).purpose(Buy(object: Gift().plural()))
// → She goes to buy gifts.

Watch(subject: She(), object: He(), complement: Buy(object: Gift().plural()))
// → She watches him buy gifts.
```

## SwiftUIとの対応

| SwiftUI | EnglishGrammarKit |
|---|---|
| `View` | `Clause`（節）と `NounPhrase`（名詞句） |
| `init` の引数 | ないと文が壊れるもの。主語、目的語、補語 |
| modifier | 外しても文が成り立つもの。形容詞、副詞、前置詞句、関係代名詞の節 |
| `ModifiedContent<Text, …>` | `ModifiedNoun<Phone, Old>`、`ModifiedVerb<…, Quickly>` |
| `EnvironmentValues` | 時制、否定、疑問、数、格。中にある関係代名詞の節にも、時制が届く |
| `body` | 自分の部品を `body` で組み立てられる |

外側の `.tense(Past())` は、関係代名詞の節にも届きます。節に自分の `.tense` があれば、そちらが勝ちます。

## 単語を足す

1語が1つの型です。その単語の文法は、準拠する protocol で決まります。

```swift
struct Keyboard: CountableNoun, RefersToThing { static let forms = CountableForms("keyboard") }
struct Engineer: CountableNoun, RefersToPerson { static let forms = CountableForms("engineer") }
struct Advice: UncountableNoun { static let spelling = Spelling("advice") }
struct Heavy: AttributiveAdjective { static let form = AdjectiveForm("heavy", .size) }
struct Loudly: MannerAdverb { static let text = "loudly" }

enum DrinkVerb: IntransitiveVerb, TransitiveVerb {
  static let forms = VerbForms("drink", past: "drank", pastParticiple: "drunk")
}
typealias Drink<P: SentencePattern, S: Saturation> = VerbFrame<DrinkVerb, P, S>
```

最初から入っている単語は [Vocabulary](Sources/EnglishGrammarKit/Vocabulary) に、品詞ごとにまとめています。

`Table` など、SwiftUIと同じ名前の型があります。両方を `import` したファイルでは、`EnglishGrammarKit.Table()` と書きます。

単語は型なので、実行中に届いた文字列から単語を作ることはできません。

## アプリで使う

`render()` は `Rendering` を返します。`Codable` なので、JSONで渡すこともできます。

```
let token = sentence.tokens[4]               // "the"
sentence.text                                // 文全体。token.range はこの中の位置
sentence.head(of: token)?.text               // "phone"（かかる先）
sentence.node(containing: token)?.role       // .determiner
```

`picked … up` のように離れた動詞も、1つのノードになります。省略した関係代名詞は、`tokenIDs` が空のノードとして木に残ります。

## まだできないこと

- 進行形、受け身、命令文、比較、所有の 's
- 分詞（a sleeping child）
- `She can go tomorrow.` のように、助動詞と一緒に使う時の語
- `something good` のように、後ろに置く形容詞
- 従属接続詞（because, when, if）と、I think that … の節
- When / Where / Why / How の疑問文、whose、on which の形
- `picked the phone up` の語順
- 英文からこのコードを作る、逆方向の変換

## Xcodeで試す

[Playgrounds](Sources/EnglishGrammarKit/Playgrounds) に、`#Playground` で書いた例があります。Xcode 26以降で `Package.swift` を開き、スキームに `EnglishGrammarKit`、実行先にMy Macを選んで、例のファイルのcanvasを表示します。

## 確かめ方

```sh
swift test
Scripts/check-rejected.sh   # 間違った文が、想定した理由で弾かれるか
Scripts/check-book.sh       # 本とREADMEの例が、書いてあるとおりになるか
Scripts/build-docs.sh _site # 本をWebページにする（mainに入ると、GitHub Pagesに公開される）
```

Swift 6.0以降が必要です。Appleのプラットフォームでは、macOS 14かiOS 17以降で使えます。

ライブラリはAppleのフレームワークに依存していません。`#Playground` の例だけがXcodeの `Playgrounds` を使い、それがない環境では読み飛ばされます。
