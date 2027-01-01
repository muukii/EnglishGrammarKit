// 準動詞。動詞句が、名詞や形容詞、副詞のように働く形です。
//
//     let gifts = Gift().plural()
//
//     // 動詞句。まだ形が決まっていない
//     Buy {
//       gifts
//     }
//
//     // 動名詞: buying gifts
//     Gerund {
//       Buy {
//         gifts
//       }
//     }
//
//     // to 不定詞: to buy gifts
//     ToInfinitive {
//       Buy {
//         gifts
//       }
//     }
//
//     // 原形不定詞: watch him buy gifts
//     Watch {
//       He()
//       Buy {
//         gifts
//       }
//     }

/// 準動詞の句。動詞句を、ほかの品詞の働きができる形に変えたものです。
///
/// どの働きができるかは、準拠している protocol で分かります。
///
/// | 句 | 名詞の働き | 形容詞の働き | 副詞の働き | 補語 |
/// |---|---|---|---|---|
/// | ``ToInfinitive`` | ○ | ○ | ○ | ○ |
/// | ``Gerund`` | ○ | | | ○ |
/// | ``BareInfinitive`` | | | | ○ |
///
/// 分詞（a sleeping child）は、まだありません。
///
/// - 正: `Buying gifts is stressful.`
/// - 誤: `Buy gifts is stressful.` → 動詞句のままでは、名詞の働きができない
///
/// 用語: verbal（準動詞）の句。学校文法の用語です。
///
/// 出典: [Nonfinite verb, Wikipedia](https://en.wikipedia.org/wiki/Nonfinite_verb)
public protocol VerbalPhrase: Phrase {}

// MARK: - to 不定詞

/// to 不定詞。3つの用法があり、準拠している protocol がそのまま用法の一覧です。
///
/// - 名詞的用法（``Nominal``）: She wants **to buy a gift**.
/// - 形容詞的用法（``Adjectival``）: She has a book **to read**.
/// - 副詞的用法（``Adverbial``）: She came **to see him**.
///
/// ```swift
/// // 名詞的用法
/// She {
///   Want {
///     ToInfinitive {
///       Buy {
///         A {
///           Gift()
///         }
///       }
///     }
///   }
/// }
///
/// // 形容詞的用法
/// She {
///   Buy {
///     A {
///       Book()
///     }
///     .to { book in
///       Read {
///         book
///       }
///     }
///   }
/// }
///
/// // 副詞的用法
/// She {
///   Come()
/// }
/// .purpose {
///   See {
///     He()
///   }
/// }
/// ```
///
/// - 正: `She wants to buy a gift.`
/// - 誤: `She talked about to buy a gift.` → 前置詞の後ろは動名詞にする
///
/// 用語: to-infinitive（to 不定詞）。文法の用語です。
///
/// 出典: [Infinitive, Wikipedia](https://en.wikipedia.org/wiki/Infinitive)、[Infinitives, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/infinitives?page=1)
public struct ToInfinitive<Content: VerbHeaded>: VerbalPhrase, Nominal, Adjectival, Adverbial, Complement {
  public typealias Number = Singular
  public typealias Referent = Thing

  let content: Content

  /// 動詞句を中に書く形:
  ///
  /// ```swift
  /// ToInfinitive {
  ///   Buy {
  ///     Gift().plural()
  ///   }
  /// }
  /// ```
  public init(_ content: () -> Content) where Content: VerbPhrase, Content.Saturation == Subjectless { self.content = content() }

  /// 名詞にかかる to 不定詞。どこか1か所が空いています。
  init(modifier content: Content) { self.content = content }

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(
      head: .infinitive(content._resolve(in: environment.innerClause())), agreement: .thirdSingular)
  }

  public func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment) {
    phrase.infinitives.append(
      content._resolve(in: environment.relativeClause(antecedent: phrase.agreement)))
  }

  public func _attach(to clause: inout _ResolvedClause, in environment: _GrammarEnvironment) {
    clause.adjuncts.append(.purpose(content._resolve(in: environment.innerClause())))
  }
}

@available(*, unavailable, message: "前置詞の後ろに to 不定詞は置けません。動名詞にします: about buying")
extension ToInfinitive: PrepositionObject {}

extension VerbHeaded {
  /// 目的を表す to 不定詞を付けます（副詞的用法）: She came **to see him**.
  ///
  /// - 正:
  ///
  ///   ```swift
  ///   She {
  ///     Come()
  ///   }
  ///   .purpose {
  ///     See {
  ///       He()
  ///     }
  ///   }
  ///   ```
  public func purpose<C: VerbPhrase>(_ phrase: () -> C) -> Modified<ToInfinitive<C>> where C.Saturation == Subjectless {
    modified(ToInfinitive(modifier: phrase()))
  }
}

extension _VerbPhraseCore {
  public func purpose<C: VerbPhrase>(_ phrase: () -> C) -> ModifiedVerb<Self, ToInfinitive<C>>
  where C.Saturation == Subjectless { modified(ToInfinitive(modifier: phrase())) }
}

extension NounPhrase where Form: DescribableForm {
  /// to 不定詞で説明します（形容詞的用法）: a book **to read**, a friend **to help me**
  ///
  /// クロージャが受け取る ``Gap`` は、前の名詞が抜けたあとの場所です。目的語にも主語にもできます。
  ///
  /// - 正: a book to read
  ///
  ///   ```swift
  ///   A {
  ///     Book()
  ///   }
  ///   .to { book in
  ///     Read {
  ///       book
  ///     }
  ///   }
  ///   ```
  /// - 誤: a book to read it
  ///
  ///   ```swift
  ///   A {
  ///     Book()
  ///   }
  ///   .to { _ in
  ///     Read {
  ///       It()
  ///     }
  ///   }
  ///   ```
  public func to<C: VerbHeaded>(_ phrase: (Gap<Self>) -> C) -> DescribedNoun<Self, ToInfinitive<C>>
  where C.Saturation: IncompleteInfinitive, C.Saturation.Missing == Self, C.Finiteness: _NoStatedTense {
    described(ToInfinitive(modifier: phrase(Gap())))
  }

  @available(*, unavailable, message: "空いた場所がありません。a book to read it のように、二重に書いていませんか")
  public func to<C: VerbHeaded>(_ phrase: (Gap<Self>) -> C) -> Self where C.Saturation == Subjectless { self }

  @available(*, unavailable, message: "名詞にかかる to 不定詞に、主語や時制、助動詞は付きません。主語を書くなら that を使います")
  public func to<C: VerbHeaded>(_ phrase: (Gap<Self>) -> C) -> Self where C.Saturation: HasSubject { self }
}

// MARK: - 動名詞

/// 動名詞。動詞句が、名詞の働きをする形です: buying gifts
///
/// 主語にも、目的語にも、前置詞の目的語にもなります。後ろに複数形があっても、単数として扱います。
///
/// - 正: `Buying gifts is stressful.` / `She talked about buying gifts.`
/// - 誤: `Buying gifts are stressful.` / `She talked about buy gifts.`
///
/// 用語: gerund（動名詞）。文法の用語です。
///
/// 出典: [Gerund, Wikipedia](https://en.wikipedia.org/wiki/Gerund)、['-ing' forms, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/ing-forms)
public struct Gerund<Content: VerbPhrase>: VerbalPhrase, PrepositionObject, Nominal, Complement {
  public typealias Number = Singular
  public typealias Referent = Thing

  let content: Content

  /// 動詞句を中に書く形:
  ///
  /// ```swift
  /// Gerund {
  ///   Buy {
  ///     Gift().plural()
  ///   }
  /// }
  /// ```
  public init(_ content: () -> Content) where Content.Saturation == Subjectless { self.content = content() }

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(
      head: .gerund(content._resolve(in: environment.innerClause())), agreement: .thirdSingular)
  }
}

extension _GeneralDeterminer {
  @available(*, unavailable, message: "目的語などを取る動名詞に、冠詞は付きません")
  public func callAsFunction<C: VerbPhrase>(_ gerund: () -> Gerund<C>) -> Gerund<C> { gerund() }
}

extension _SingularDeterminer {
  @available(*, unavailable, message: "目的語などを取る動名詞に、冠詞は付きません")
  public func callAsFunction<C: VerbPhrase>(_ gerund: () -> Gerund<C>) -> Gerund<C> { gerund() }
}

// MARK: - 原形不定詞

/// 原形不定詞。to の付かない不定詞で、知覚動詞や使役動詞の補語になります: watch him **open** it
///
/// 主語の中に do があれば、be の補語にもなります（``SubjectWithDo``）: All he did was **treat** you.
///
/// - 正: `She watched him open it.`
/// - 誤: `She watched him to open it.`
///
/// 用語: bare infinitive（原形不定詞）。文法の用語です。
///
/// 出典: [Infinitive, Wikipedia](https://en.wikipedia.org/wiki/Infinitive)、[村岡宗一郎「英語における使役動詞と知覚動詞の補文における不定詞の選択制限に関する通時的・共時的研究」（要旨）](https://nihon-u.repo.nii.ac.jp/record/2002100/files/Muraoka-Soichiro-1.pdf)
public struct BareInfinitive<Content: VerbPhrase>: VerbalPhrase, Complement, _Argument {
  let content: Content

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(
      head: .bareInfinitive(content._resolve(in: environment.innerClause())), agreement: .thirdSingular)
  }

  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement {
    .bareInfinitive(content._resolve(in: environment.innerClause()))
  }
}

extension ToInfinitive { public typealias _SubjectDemand = _AnySubject }
extension Gerund { public typealias _SubjectDemand = _AnySubject }
extension BareInfinitive { public typealias _SubjectDemand = _DoneAction }

// MARK: - 主語のある節は、準動詞にできない

/// A verb phrase that stands in for the result of code that doesn't compile.
public typealias _NoPhrase = VerbFrame<BeVerb, SV, Subjectless>

extension ToInfinitive where Content == _NoPhrase {
  @available(*, unavailable, message: "to 不定詞や動名詞、原形不定詞にする動詞に、主語は書きません。動詞句だけを渡します")
  public init<C: Clause>(_ clause: () -> C) { fatalError() }
}

extension Gerund where Content == _NoPhrase {
  @available(*, unavailable, message: "to 不定詞や動名詞、原形不定詞にする動詞に、主語は書きません。動詞句だけを渡します")
  public init<C: Clause>(_ clause: () -> C) { fatalError() }
}

extension VerbHeaded {
  @available(*, unavailable, message: "to 不定詞や動名詞、原形不定詞にする動詞に、主語は書きません。動詞句だけを渡します")
  public func purpose<C: Clause>(_ clause: () -> C) -> Self { self }
}
