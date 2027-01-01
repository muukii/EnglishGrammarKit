// 前置詞句。名詞に付ければ名詞に、節に付ければ動詞にかかります。
//
//     // 部屋で見た
//     I {
//       See {
//         The {
//           Man()
//         }
//       }
//     }
//     .in {
//       The {
//         Room()
//       }
//     }
//
//     // 部屋にいる男を見た
//     I {
//       See {
//         The {
//           Man()
//         }
//         .in {
//           The {
//             Room()
//           }
//         }
//       }
//     }
//
// 型では、ModifiedNoun<…, On<…>> と ModifiedVerb<…, On<…>> の違いになります。

/// 前置詞。名詞句や動名詞の前に置き、前置詞句を作る語です。
///
/// 後ろの代名詞は目的格になります（with him）。後ろに動詞を続けるときは、動名詞にします（about buying）。
///
/// - 正: `on the table`
/// - 誤: `on table` → 可算名詞の単数に限定詞がない
///
/// 用語: preposition（前置詞）。文法の用語です。
///
/// 出典: [Preposition and postposition, Wikipedia](https://en.wikipedia.org/wiki/Preposition_and_postposition)
public protocol Preposition: Word {
  static var text: String { get }
}

/// 場所を表せる前置詞: on, in, at
///
/// 用語: このパッケージの名前です。場所を表す前置詞と、その句です。
///
/// 出典: [Preposition and postposition, Wikipedia](https://en.wikipedia.org/wiki/Preposition_and_postposition)
public protocol PlacePreposition: Preposition {}

/// 本来の目的で行く場所の前で、冠詞が要らない前置詞: at, to, from
///
/// in school や after school とも言いますが、いま書けるのはこの3つだけです。
///
/// - 正: `go to school`
///
/// 用語: このパッケージの名前です。go to school のように、本来の目的で行くとき冠詞が付かない、という規則をもとにしています。
///
/// 出典: [Articles: 'the' or no article, British Council](https://learnenglish.britishcouncil.org/beginner-grammar/articles-2)
public protocol TakesActivityPlace: Preposition {}

/// 前置詞句。前置詞と、その目的語のまとまりです: on the table
///
/// 名詞にかかれば形容詞の働き、動詞にかかれば副詞の働きをします。同じ句でも、付けた所で意味が変わります。
///
/// ```swift
/// // 部屋にいる男を見た（形容詞の働き）
/// I {
///   See {
///     The {
///       Man()
///     }
///     .in {
///       The {
///         Room()
///       }
///     }
///   }
/// }
///
/// // 部屋で、男を見た（副詞の働き）
/// I {
///   See {
///     The {
///       Man()
///     }
///   }
/// }
/// .in {
///   The {
///     Room()
///   }
/// }
/// ```
///
/// 用語: prepositional phrase（前置詞句）。文法の用語です。
///
/// 出典: [Preposition and postposition, Wikipedia](https://en.wikipedia.org/wiki/Preposition_and_postposition)
public struct PrepositionalPhrase<P: Preposition, Object: _Argument>: Phrase, Adjectival, Adverbial, _RequiredPhrase {
  let object: Object

  /// 目的語を中に書く形:
  ///
  /// ```swift
  /// On {
  ///   The {
  ///     Table()
  ///   }
  /// }
  /// ```
  public init(_ object: () -> Object) where Object: PrepositionObject { self.object = object() }
  /// 本来の目的で行く場所:
  ///
  /// ```swift
  /// At {
  ///   School()
  /// }
  /// ```
  public init(_ place: () -> Object) where Object: ActivityPlaceNoun, P: TakesActivityPlace { object = place() }
  /// 目的語が空いた形: the music that she listens `to ▢`。動詞の `{ }` の中に書きます:
  ///
  /// ```swift
  /// Listen {
  ///   To {
  ///     music
  ///   }
  /// }
  /// ```
  public init<A: Antecedent>(_ gap: () -> Object) where Object == Gap<A> { object = gap() }
  @available(*, unavailable, message: "前置詞の後ろに動詞を続けるときは、動名詞にします。To { Gerund { … } } のように書きます: get to talking")
  public init<C: VerbPhrase>(_ phrase: () -> C) where Object == Gerund<C> { fatalError() }

  init(filledWith object: Object) { self.object = object }

  public func _resolveRequired(in environment: _GrammarEnvironment) -> _ResolvedRequiredPhrase {
    _ResolvedRequiredPhrase(phrase: resolvePhrase(in: environment), role: .prepositionalPhrase)
  }

  func resolvePhrase(in environment: _GrammarEnvironment) -> ResolvedPrepositionalPhrase {
    ResolvedPrepositionalPhrase(preposition: P.text, object: object._resolveArgument(.objective, in: environment))
  }

  public func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment) {
    phrase.prepositionalPhrases.append(resolvePhrase(in: environment))
  }

  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.prepositionalPhrase(resolvePhrase(in: environment)))
  }
}

/// 場所を表す前置詞句。be の補語の位置や、put に必要な場所に使います。
///
/// - 正: `The phone is on the table.` / `She put it on the table.`
/// - 誤: `She put it.` → 場所がない
///
/// 用語: このパッケージの名前です。場所を表す前置詞と、その句です。
///
/// 出典: [Preposition and postposition, Wikipedia](https://en.wikipedia.org/wiki/Preposition_and_postposition)
public protocol PlacePhrase: Phrase, _RequiredPhrase {}

extension PrepositionalPhrase: PlacePhrase where P: PlacePreposition {}

// MARK: - 目的語が空いた前置詞句

/// 前置詞だけが後ろに残った形: the table that `he left the phone on ▢`
///
/// 関係代名詞や疑問詞、to 不定詞の前の名詞が、前置詞の目的語にあたるときの形です。
///
/// - 正: `What does she talk about?` / `music to listen to`
/// - 誤: `What does she talk about it?`
///
/// 用語: stranded preposition（前置詞残留）。文法の用語です。preposition stranding という用語は、1964年に作られたとされます。
///
/// 出典: [Preposition stranding, Wikipedia](https://en.wikipedia.org/wiki/Preposition_stranding)
public struct StrandedPreposition<Content: _VerbPhraseCore, P: Preposition, Missing: Antecedent>: _VerbPhraseCore
where Content.Saturation == Subjectless {
  public typealias Head = Content.Head
  public typealias Saturation = MissingPrepositionObject<Subjectless, Missing>
  public typealias _SubjectDemand = Content._SubjectDemand

  let content: Content
  let phrase: PrepositionalPhrase<P, Gap<Missing>>

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    var clause = content._resolve(in: environment)
    phrase._attach(to: &clause, in: environment)
    return clause
  }
}

extension _VerbPhraseCore where Saturation == Subjectless {
  func stranded<P: Preposition, A: Antecedent>(_: P.Type, _ gap: Gap<A>) -> StrandedPreposition<Self, P, A> {
    StrandedPreposition(content: self, phrase: PrepositionalPhrase(filledWith: gap))
  }
}
