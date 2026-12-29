// 文型。動詞の周りに、ないと文が壊れるものがどう並ぶかです。
//
// 5文型に、場所などの前置詞句（A）が必要な形を足しています。7文型で分ける文法書の SVA と SVOA です。

/// 文型。述語の型を見ると、どの文型に何が入っているかが分かります。
///
/// ```swift
/// Like {
///   Music()
/// }
///
/// // VerbFrame<LikeVerb, SVO<Music>, Subjectless>
/// ```
///
/// 名前は文型の名前です。S の主語は、文型の中ではなく、節の型（``SubjectPredicate``）に入ります。
///
/// 用語: 5文型。学校文法の用語です。Onions の述部の分類をもとに、細江 (1917) が発表したのが起源とされます。
///
/// 出典: [川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)
public protocol SentencePattern: Sendable {
  /// What this pattern asks of the subject.
  associatedtype _SubjectDemand: Sendable = _AnySubject
  func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments
}

/// 第1文型。主語 + 動詞: She sleeps.
///
/// 用語: 第1文型。学校文法の用語です。S は主語、V は動詞です。
///
/// 出典: [川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)、[English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)
public struct SV: SentencePattern {
  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments { _ResolvedArguments() }
}

/// A phrase that a sentence pattern asks for: a ``Place``, or the preposition that a verb takes its object with.
public protocol _RequiredPhrase: Sendable {
  func _resolveRequired(in environment: _GrammarEnvironment) -> _ResolvedRequiredPhrase
}

/// 文型に必要な場所: put it **on the table**, be **on the table**
///
/// ふつうの場所は外しても文が成り立ちますが、put や「〜にある」の be では外せません。
///
/// - 正: `She put it on the table.`
/// - 誤: `She put it.`
///
/// 用語: このパッケージの名前です。文に必要な場所の語句（obligatory adverbial）です。
///
/// 出典: [Adverbial, Wikipedia](https://en.wikipedia.org/wiki/Adverbial)
public struct Place<P: PlacePhrase>: _RequiredPhrase {
  let phrase: P

  public func _resolveRequired(in environment: _GrammarEnvironment) -> _ResolvedRequiredPhrase {
    var required = phrase._resolveRequired(in: environment)
    required.role = .place
    return required
  }
}

/// 第1文型に、必要な前置詞句が付いた形: She listens to music. / The phone is on the table.
///
/// 用語: SVA。文型を7つに分ける文法書の用語で、A は副詞要素（adverbial）です。5文型にはありません。
///
/// 出典: [English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)、[Adverbial, Wikipedia](https://en.wikipedia.org/wiki/Adverbial)
public struct SVA<Phrase: _RequiredPhrase>: SentencePattern {
  let phrase: Phrase

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      phrase: phrase._resolveRequired(in: environment)
    )
  }
}

/// 第2文型。主語 + 動詞 + 補語: She looks happy.
///
/// 補語が名詞のときは、主語と数をそろえます。
///
/// 用語: 第2文型。学校文法の用語です。S は主語、V は動詞、C は補語です。
///
/// 出典: [川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)、[English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)
public struct SVC<C: _ComplementPosition>: SentencePattern {
  public typealias _SubjectDemand = C._SubjectDemand

  let complement: C

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      complement: complement._resolveComplement(in: environment)
    )
  }
}

/// 第2文型で、本当の主語を後ろに回した形: It is great to watch movies.
///
/// 用語: このパッケージの名前です。第2文型を、形式主語の it で始めた形です。
///
/// 出典: [Anticipatory It, The Editor's Manual](https://editorsmanual.com/articles/anticipatory-it-sentence-structure/)
public struct FormalSVC<C: _ComplementPosition, RealSubject: VerbPhrase>: SentencePattern {
  public typealias _SubjectDemand = _FormalSubject

  let complement: C
  let realSubject: ToInfinitive<RealSubject>

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      complement: complement._resolveComplement(in: environment),
      realSubject: realSubject.content._resolve(in: environment.innerClause())
    )
  }
}

/// 第3文型。主語 + 動詞 + 目的語: She likes music.
///
/// 用語: 第3文型。学校文法の用語です。S は主語、V は動詞、O は目的語です。
///
/// 出典: [川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)、[English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)
public struct SVO<Object: _Argument>: SentencePattern {
  let object: Object

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      object: object._resolveArgument(.objective, in: environment)
    )
  }
}

/// 第3文型に、必要な前置詞句が付いた形: She put it on the table. / She gave it to him.
///
/// 用語: SVOA。文型を7つに分ける文法書の用語で、A は副詞要素（adverbial）です。5文型にはありません。
///
/// 出典: [English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)、[Adverbial, Wikipedia](https://en.wikipedia.org/wiki/Adverbial)
public struct SVOA<Object: _Argument, Phrase: _RequiredPhrase>: SentencePattern {
  let object: Object
  let phrase: Phrase

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      object: object._resolveArgument(.objective, in: environment),
      phrase: phrase._resolveRequired(in: environment)
    )
  }
}

/// 第4文型。主語 + 動詞 + 間接目的語 + 直接目的語: She gave him a book.
///
/// 用語: 第4文型。学校文法の用語です。S は主語、V は動詞、O は目的語です。
///
/// 出典: [川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)、[English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)
public struct SVOO<IndirectObject: _Argument, DirectObject: _Argument>: SentencePattern {
  let indirectObject: IndirectObject
  let directObject: DirectObject

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      indirectObject: indirectObject._resolveArgument(.objective, in: environment),
      object: directObject._resolveArgument(.objective, in: environment)
    )
  }
}

/// 第5文型。主語 + 動詞 + 目的語 + 補語: She made him happy. / She watched him open the box.
///
/// 用語: 第5文型。学校文法の用語です。S は主語、V は動詞、O は目的語、C は補語です。
///
/// 出典: [川嶋正士「5文型の史的研究」](https://senshu-u.repo.nii.ac.jp/record/13506/files/2022HR07.pdf)、[English clause element, Wikipedia](https://en.wikipedia.org/wiki/English_clause_element)
public struct SVOC<Object: _Argument, C: _ComplementPosition>: SentencePattern {
  let object: Object
  let complement: C

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      object: object._resolveArgument(.objective, in: environment),
      complement: complement._resolveComplement(in: environment)
    )
  }
}
