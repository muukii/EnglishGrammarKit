# EnglishGrammarKit

英語の文法を、Swiftの型を通して感覚的に学ぶためのパッケージです。

型の力で文法を完全に制御できるかを試す、実験的なプロジェクトです。型の名前の短さや、コンパイルの速さよりも、型で文法を守ることを優先します。

文法書の形の説明は、[EnglishGrammarKitの本](https://muukii.github.io/EnglishGrammarKit/)で読めます。部品を選んで英文を組み立てる[Playground](https://muukii.github.io/EnglishGrammarKit/playground/)は、ブラウザで動きます。

文の構造をSwiftUIのように書くと、正しい英文と「どの単語がどこにかかるか」の木が出ます。文法に合わない文は、コンパイルできません。

```swift
import EnglishGrammarKit

let sentence = She {
  PickUp {
    The {
      Phone().old()
    }
    .that { phone in
      He {
        Leave {
          phone
        }
      }
      .tense(.past)
      .on {
        The {
          Table()
        }
      }
    }
  }
}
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

`{ }` の中には、その語が必要とするものを書きます。主語には述語、動詞には目的語や補語、限定詞には名詞です。ドットは、外せる修飾語と、時制や否定です。

## 文法書のように読む

ドキュメントは、文法書の形で10章に分けています。Xcodeで `Package.swift` を開き、Product > Build Documentationを選ぶと読めます。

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

struct EatVerb: IntransitiveVerb, TransitiveVerb   // 自動詞でも他動詞でもある
struct GiveVerb: GiveTypeVerb                      // 目的語を2つ取れて、to で書き換えられる
```

`Phone()` は語で、`The { Phone() }` は句です。主語や目的語になれるのは句だけなので、冠詞を忘れるとコンパイルできません。間違えると、理由がエラーに出ます。

```swift
She {
  Buy {
    Phone()
  }
}
// error: 可算名詞の単数には a / the / my などが必要です

She {
  Buy {
    It()
  }
}
.modal(.can)
.tense(.past)
// error: 助動詞の後ろは原形です

FormalIt {
  Be {
    Happy()
    ToInfinitive {
      See {
        You()
      }
    }
  }
}
// error: happy は人の気持ちです。it is ではなく I am happy to … とします

She {
  Listen {
    Music()
  }
}
// error: listen は自動詞です。「〜を聞く」は listen to … で、To { … } に書きます

She {
  PickUp {
    The {
      Phone()
    }
    .that { _ in
      He {
        Leave {
          It()
        }
      }
    }
  }
}
// error: 節に空いた場所がありません。the phone that he left it のように、二重に書いていませんか
```

## 文がまるごと型になる

単語も、限定詞も、時制も、1つずつが型です。文を書くと、書いたことがすべて型に残ります。

```swift
let sentence = She {
  Like {
    The {
      Phone().old()
    }
  }
}
.tense(.past)

print(type(of: sentence))
// SubjectPredicate<
//   Past<NoTime>,        ← 時制
//   She,                 ← 主語
//   VerbFrame<LikeVerb, SVO<DeterminedNoun<ModifiedNoun<Phone, Old>, The>>, Subjectless>,  ← 述語
//   Affirmative,         ← 肯定
//   SimpleAspect,        ← 完了形ではない
//   Complete             ← 足りないものがない
// >
print(MemoryLayout.size(ofValue: sentence))  // 0
```

値は0バイトです。型のほかには、何も持っていません。

### 書く順とtypeの順

書く順は書きやすさのため、typeの順は文法のまとまりのためにあります。同じ文は、限定詞と形容詞、時制と副詞をどの順に書いても、同じ型になります。

```swift
var sentence = She {
  Buy {
    A {
      Phone().old()
    }
  }
}
.tense(.past)
.manner(.quickly)

// 同じ型なので、代入できる
sentence = She {
  Buy {
    A {
      Phone()
    }
    .old()
  }
}
.manner(.quickly)
.tense(.past)
```

主語は述語の前、時制は節の先頭、限定詞は形容詞の外側に入ります。形容詞どうし、副詞や前置詞句どうしだけは、書いた順が型に残ります。

自分の節を `body` で組み立てるときは、`some PlainClause<BuyVerb>` と書きます。まだ何も付いていない節という意味で、外から時制、否定、完了形を付けられます。

次の文も書けて、これも0バイトです。

```swift
Gerund {
  Buy {
    Gift().plural()
  }
}
.predicate {
  Be {
    Stressful()
  }
}
.modal(.can)
.but {
  FormalIt {
    Be {
      Great()
      ToInfinitive {
        Watch {
          Someone()
          Open {
            A {
              Gift()
            }
            .that(.omitted) { gift in
              You {
                Buy {
                  TheySingular()
                  gift
                }
              }
              .perfect(.contracted)
            }
          }
        }
        .purpose {
          See {
            Their {
              Reaction()
            }
          }
        }
      }
    }
  }
  .modal(.can)
  .focus(.also)
}
// → Buying gifts can be stressful, but it can also be great to watch someone open a gift you've bought them to see their reaction.
```

規則の一覧は [付録A](Sources/EnglishGrammarKit/EnglishGrammarKit.docc/Rules.md) にあります。規則ごとに、表している型、弾かれる例、出典、型にしていないことを書いています。

## 5文型

2つ必要な動詞には、英語の語順で2つ並べます。

```swift
// SV   She sleeps.
She {
  Sleep()
}

// SVC  She looks happy.
She {
  Look {
    Happy()
  }
}

// SVO  She likes music.
She {
  Like {
    Music()
  }
}

// SVOO  She gives him a book.
She {
  Give {
    He()
    A {
      Book()
    }
  }
}

// SVOC  She makes him happy.
She {
  Make {
    He()
    Happy()
  }
}
```

make him a teacher のように、make に名詞が2つ並んで文型が決まらないときだけは、名前を付けて書き分けます。同じ英文でも、構造が違えば木が変わります。

```swift
// 彼に先生を作る
She {
  Make(
    indirectObject: .he,
    directObject: A {
      Teacher()
    }
  )
}

// 彼を先生にする
She {
  Make(
    object: .he,
    complement: A {
      Teacher()
    }
  )
}

// どちらも She makes him a teacher.

// in は see にかかる
I {
  See {
    The {
      Man()
    }
  }
}
.in {
  The {
    Room()
  }
}

// in は man にかかる
I {
  See {
    The {
      Man()
    }
    .in {
      The {
        Room()
      }
    }
  }
}

// どちらも I see the man in the room.
```

## 動詞句と準動詞

動詞に目的語などを渡すと、動詞句になります。それだけでは文になりませんが、主語の中に書くと節に、準動詞にすると、ほかの文の部品になります。

```swift
Gerund {
  Buy {
    Gift().plural()
  }
}
.predicate {
  Be {
    Stressful()
  }
}
// → Buying gifts is stressful.

She {
  Want {
    ToInfinitive {
      Buy {
        Gift().plural()
      }
    }
  }
}
// → She wants to buy gifts.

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

She {
  Go()
}
.purpose {
  Buy {
    Gift().plural()
  }
}
// → She goes to buy gifts.

She {
  Watch {
    He()
    Buy {
      Gift().plural()
    }
  }
}
// → She watches him buy gifts.
```

`Gerund { … }` や `The { … }` が主語のときは、Swiftの構文ですぐ後ろに `{ }` を続けられないので、`.predicate { … }` で述語を続けます。

## 文の中の疑問文

疑問文をそのまま動詞の中に入れると、間接疑問文になります。語順は平叙文に戻り、Yes / No の疑問文には whether が付きます。

```swift
I {
  Know {
    What { thing in
      She {
        Buy {
          thing
        }
      }
    }
    .tense(.past)
  }
}
// → I know what she bought.

She {
  Wonder {
    He {
      Come()
    }
    .question()
    .modal(.can)
  }
}
// → She wonders whether he can come.
```

中は the phone that she bought の節と同じく、1か所が空いています。関係代名詞の節は名詞を説明し、間接疑問文は名詞の働きをします。

## help と get to

help の後ろには、動詞の原形を続けられます。want go のような文は、コンパイルできません。

```swift
She {
  Help {
    He()
    Carry {
      The {
        Box()
      }
    }
  }
}
.tense(.past)
// → She helped him carry the box.
```

get to の to は2つあり、型も別です。

```swift
// 不定詞の to: 話す機会があった
We {
  Get {
    ToInfinitive {
      Talk()
    }
  }
}
.tense(.past)
// → We got to talk.

// 前置詞の to: 話し始めた
We {
  Get {
    To {
      Gerund {
        Talk()
      }
    }
  }
}
.tense(.past)
// → We got to talking.
```

look forward to seeing him が -ing になるのも、to が前置詞だからです。

## 程度と比較

very や as は、形容詞や副詞にかかる程度の語です。as soon as possible も、決まり文句ではなく、部品から組み立てます。

```swift
He {
  Run()
}
.adverb {
  Quickly().degree {
    As {
      He {
        Can()
      }
    }
  }
}
// → He runs as quickly as he can.

She {
  Reply()
}
.adverb {
  Soon().degree {
    As {
      Possible()
    }
  }
}
.modal(.should)
// → She should reply as soon as possible.
```

## SwiftUIとの対応

| SwiftUI | EnglishGrammarKit |
|---|---|
| `View` | `Clause`（節）と `NounPhrase`（名詞句） |
| `VStack { … }` の中身 | ないと文が壊れるもの。述語、目的語、補語、限定詞の後ろの名詞 |
| modifier | 外しても文が成り立つもの。形容詞、副詞、前置詞句、関係代名詞の節 |
| `ModifiedContent<Text, …>` | `ModifiedNoun<Phone, Old>`、`ModifiedVerb<…, Quickly>`。ただし、書いた順ではなく文法のまとまりの順に入る |
| `EnvironmentValues` | 時制、否定、疑問、数、格。中にある関係代名詞の節にも、時制が届く |
| `body` | 自分の部品を `body` で組み立てられる |

外側の `.tense(.past)` は、関係代名詞の節にも届きます。節に自分の `.tense` があれば、そちらが勝ちます。

### 1語なら、ドットで書ける

`( )` に語を1つだけ渡す所は、`.buttonStyle(.plain)` のようにドットで書けます。`.past` は `Past()` を短く書いたもので、どちらでも同じ型になります。

```swift
She {
  Work()
}
.tense(.past(.yesterday))
// → She worked yesterday.

She {
  Work()
}
.modal(.can)
.manner(.quickly, at: .end)
// → She can work quickly.

She {
  Buy {
    A {
      Phone().adjective(.old)
    }
  }
}
// → She buys an old phone.
```

2語以上の句や節は、`{ }` の中に書きます。

```swift
She {
  Work()
}
.tense(
  .past {
    Last {
      Night()
    }
  }
)
.but {
  He {
    Sleep()
  }
  .tense(.past)
}
// → She worked last night, but he slept.
```

## 単語を足す

1語が1つの型です。その単語の文法は、準拠する protocol で決まります。

```swift
struct Keyboard: CountableNoun, RefersToThing { static let forms = CountableForms("keyboard") }
struct Engineer: CountableNoun, RefersToPerson { static let forms = CountableForms("engineer") }
struct Advice: UncountableNoun { static let spelling = Spelling("advice") }
struct Heavy: AttributiveAdjective { static let form = AdjectiveForm("heavy", .size) }
struct Loudly: MannerAdverb { static let text = "loudly" }

struct DrinkVerb: IntransitiveVerb, TransitiveVerb {
  static let forms = VerbForms("drink", past: "drank", pastParticiple: "drunk")
}
let Drink = DrinkVerb()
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

- 進行形、受け身、命令文、more や -er … than の比較、所有の 's
- 分詞（a sleeping child）
- `She can go tomorrow.` のように、助動詞と一緒に使う時の語
- `something good` のように、後ろに置く形容詞
- 従属接続詞（because, when, if）と、I think that … の節
- When / Where / Why / How の疑問文、whose、on which の形
- 「〜するもの」という意味の what（I like what she bought.）
- 主語や前置詞の後ろの間接疑問文、whether の代わりの if
- help him to go や want her to go のように、目的語のあとに続ける to 不定詞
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
