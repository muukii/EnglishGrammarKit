// 間接疑問文。疑問文を、文の中で名詞のように使う形です。
//
//     // What did she buy?
//     What { thing in
//       She {
//         Buy {
//           thing
//         }
//       }
//     }
//     .tense(.past)
//
//     // I know what she bought.
//     I {
//       Know {
//         What { thing in
//           She {
//             Buy {
//               thing
//             }
//           }
//         }
//         .tense(.past)
//       }
//     }
//
// 書くものは同じです。文の中に入ると、語順が平叙文に戻り、Yes / No の疑問文には whether が付きます。

/// 間接疑問文。形は従属節で、名詞の働きをします: I know **what she bought**.
///
/// 疑問文を、``TakesQuestion`` の動詞の `{ }` に入れるとできます。do は使わず、主語と動詞の順もそのままです。
///
/// 中は関係代名詞の節と同じく、1か所が空いた節です。違うのは外での働きです。
///
/// | | 中 | 働き | 例 |
/// |---|---|---|---|
/// | ``RelativeClause`` | she bought ▢ | 形容詞。名詞を説明する | the phone **that she bought** |
/// | ``IndirectQuestion`` | she bought ▢ | 名詞。問いそのものを表す | I know **what she bought**. |
///
/// - 正: `I know what she bought.` / `She wonders whether he can come.`
/// - 誤: `I know what did she buy.` → この語順は、型では書けない
///
/// 用語: indirect question（間接疑問文）。文法の用語です。言語学では interrogative content clause、embedded question とも呼びます。
///
/// 出典: [Content clause, Wikipedia](https://en.wikipedia.org/wiki/Content_clause)、[Embedded content questions, Essentials of Linguistics](https://ecampusontario.pressbooks.pub/essentialsoflinguistics2/chapter/embedded-content-questions/)、[間接疑問文, ネイティブキャンプ](https://nativecamp.net/blog/20230211-indirect_question)
public struct IndirectQuestion<Content: Clause>: Clause, Nominal where Content.Saturation == Asked {
  public typealias Head = Content.Head
  public typealias Saturation = Subordinate
  public typealias Finiteness = Content.Finiteness
  public typealias Polarity = Content.Polarity
  public typealias Aspect = Content.Aspect
  public typealias Subject = Content.Subject
  public typealias Predicate = Content.Predicate
  public typealias Number = Singular
  public typealias Referent = Thing

  let content: Content

  public var body: Self { self }

  public var _structure: SubjectPredicate<Finiteness, Subject, Predicate, Polarity, Aspect, Subordinate> {
    let structure = content._structure
    return SubjectPredicate(
      finiteness: structure.finiteness, subject: structure.subject, predicate: structure.predicate)
  }

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase {
    var clause = content._resolve(in: environment.innerClause())
    clause.isEmbedded = true
    return _ResolvedNounPhrase(head: .question(clause), agreement: .thirdSingular)
  }
}

extension _PartsBuilder {
  // know what she bought
  public static func buildBlock<V: TakesQuestion, C: Clause>(_ part: C) -> _Parts<V, SVO<IndirectQuestion<C>>, Subjectless>
  where C.Saturation == Asked { _Parts(SVO(object: IndirectQuestion(content: part))) }

  // ask him what she bought
  public static func buildBlock<V: TakesQuestion & DitransitiveVerb, I: NounPhrase, C: Clause>(_ first: I, _ second: C) -> _Parts<V, SVOO<I, IndirectQuestion<C>>, Subjectless>
  where C.Saturation == Asked { _Parts(SVOO(indirectObject: first, directObject: IndirectQuestion(content: second))) }

  @_disfavoredOverload
  @available(*, unavailable, message: "この動詞は、間接疑問文を取る動詞（TakesQuestion）に入っていません。取れるのは know、wonder、ask などです")
  public static func buildBlock<V: Verb, C: Clause>(_ part: C) -> _Parts<V, SV, Subjectless>
  where C.Saturation == Asked { fatalError() }

  @available(*, unavailable, message: "動詞の中に入れられる節は、疑問文だけです。What { … } か Who { … }、または .question() の付いた文にします。that で始まる節は、まだ書けません")
  public static func buildBlock<V: TakesQuestion, C: Clause>(_ part: C) -> _Parts<V, SV, Subjectless>
  where C.Saturation == Complete { fatalError() }
}
