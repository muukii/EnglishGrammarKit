# Playground: ブラウザで動くサイト

部品を選ぶと、英文がどう組み立つかを見られるページです。[EnglishGrammarKit](../README.md) をWebAssemblyにして、ブラウザの中で動かします。サーバーは要りません。

- 英文、コード、かかり方の木、文の型が、選んだ部品に合わせて変わります。
- 文法に合わない部品は点線になります。選ぶと、Swiftで書いたときに出るコンパイルエラーの文が出ます。
- 選んだ文はURLに残るので、そのまま人に送れます。

## 仕組み

ブラウザにはSwiftのコンパイラがないので、訪問者がSwiftを書いて試すことはできません。代わりに、コンパイラが型で確かめていることを、実行時に同じ型へ尋ねます。

```swift
// Water() に a を付けられるか = Uncountable が SingularCountForm に準拠しているか
extension Noun_: TakesSingularDeterminer where N.Form: SingularCountForm { … }
Noun_<Water>.self as? any TakesSingularDeterminer.Type
```

規則はサイトに書き写していません。

- **合うか:** ライブラリの型が、ライブラリのprotocolに準拠しているかで決まります。
- **組み立て:** 尋ねたあとは、ふつうのジェネリックな関数です。規則に合わない組み立ては、このサイトのコードとしてもコンパイルできません。
- **間違いの説明:** ライブラリの `@available(*, unavailable, message:)` を、ビルドのたびに `Scripts/generate-messages.sh` が集めます。実行時の `as?` は「利用できない準拠」も通すので、この表は合否にも使います。

`Scripts/check-verdicts.sh` は、2,000通りほどの文を本当にコンパイルして、サイトの答えと突き合わせます。通る文は英文と型が、通らない文は説明が、同じでなければ失敗します。間違いが2つ以上ある文だけは、どちらを先に説明するかが違うことがあるので、弾くことだけを確かめます。

例外が1つあります。時制と助動詞を両方選んだときだけは、尋ねる代わりに `Composer.swift` で弾いています。この場合も、上の突き合わせに入っています。

| 場所 | 中身 |
|---|---|
| `Sources/SentenceBuilder` | 選べる部品、型への質問、文の組み立て |
| `Sources/Wasm` | ブラウザから呼ぶ関数 |
| `Sources/Tool` | 突き合わせに使う道具 |
| `web` | 画面。文法の判断はしない |

## 見る

mainに入ると、文法書と一緒に https://muukii.github.io/EnglishGrammarKit/playground/ に公開されます（`.github/workflows/docs.yml`）。

プルリクエストの版は、GitHub Actionsの「Docs」の実行結果から `EnglishGrammarKit.html` をダウンロードして開くと、そのまま動きます。サイトを1つのファイルにまとめたものです。

手元で作るときは、Swift本体と、同じバージョンの[Wasm用SDK](https://www.swift.org/documentation/articles/wasm-getting-started.html)が要ります。GitHub Actionsでは6.4.4を使っています。

```sh
Site/Scripts/build.sh _site
python3 -m http.server --directory _site   # http://localhost:8000
```
