// 文型。動詞の周りに、ないと文が壊れるものがどう並ぶかです。
//
// 5文型に、場所などの前置詞句（A）が必要な形を足しています。7文型で分ける文法書の SVA と SVOA です。

/// 文型。節の型を見ると、どの文型に何が入っているかが分かります。
///
/// ```swift
/// Like(subject: She(), object: Music())
/// // VerbClause<LikeVerb, SVO<She, Music>, Complete>
/// ```
public protocol SentencePattern: Sendable {
  func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments
}

/// 第1文型。主語 + 動詞: She sleeps.
public struct SV<Subject: Argument>: SentencePattern {
  let subject: Subject

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(subject: subject._resolveArgument(.subjective, in: environment))
  }
}

/// 文型に必要な前置詞句（A）。``Place`` か、動詞が決まった前置詞で取る相手です。
///
/// - 正: `She put it on the table.` / `She listens to music.`
/// - 誤: `She put it.`
public protocol RequiredPhrase: Sendable {
  func _resolveRequired(in environment: _GrammarEnvironment) -> _ResolvedRequiredPhrase
}

/// 文型に必要な場所: put it **on the table**, be **on the table**
public struct Place<Phrase: PlacePhrase>: RequiredPhrase {
  let phrase: Phrase

  public func _resolveRequired(in environment: _GrammarEnvironment) -> _ResolvedRequiredPhrase {
    _ResolvedRequiredPhrase(phrase: phrase._resolvePhrase(in: environment), role: .place)
  }
}

/// 第1文型に、必要な前置詞句が付いた形: She listens to music. / The phone is on the table.
public struct SVA<Subject: Argument, Phrase: RequiredPhrase>: SentencePattern {
  let subject: Subject
  let phrase: Phrase

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      subject: subject._resolveArgument(.subjective, in: environment),
      phrase: phrase._resolveRequired(in: environment)
    )
  }
}

/// 第2文型。主語 + 動詞 + 補語: She looks happy.
public struct SVC<Subject: Argument, C: Complement>: SentencePattern {
  let subject: Subject
  let complement: C

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      subject: subject._resolveArgument(.subjective, in: environment),
      complement: complement._resolveComplement(in: environment)
    )
  }
}

/// 第2文型で、本当の主語を後ろに回した形: It is great to watch movies.
public struct FormalSVC<C: Complement, RealSubject: Clause>: SentencePattern {
  let complement: C
  let realSubject: ToInfinitive<RealSubject>

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      subject: FormalIt()._resolveArgument(.subjective, in: environment),
      complement: complement._resolveComplement(in: environment),
      realSubject: realSubject.content._resolve(in: environment.innerClause())
    )
  }
}

/// 第3文型。主語 + 動詞 + 目的語: She likes music.
public struct SVO<Subject: Argument, Object: Argument>: SentencePattern {
  let subject: Subject
  let object: Object

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      subject: subject._resolveArgument(.subjective, in: environment),
      object: object._resolveArgument(.objective, in: environment)
    )
  }
}

/// 第3文型に、必要な前置詞句が付いた形: She put it on the table. / She gave it to him.
public struct SVOA<Subject: Argument, Object: Argument, Phrase: RequiredPhrase>: SentencePattern {
  let subject: Subject
  let object: Object
  let phrase: Phrase

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      subject: subject._resolveArgument(.subjective, in: environment),
      object: object._resolveArgument(.objective, in: environment),
      phrase: phrase._resolveRequired(in: environment)
    )
  }
}

/// 第4文型。主語 + 動詞 + 間接目的語 + 直接目的語: She gave him a book.
public struct SVOO<Subject: Argument, IndirectObject: Argument, DirectObject: Argument>: SentencePattern {
  let subject: Subject
  let indirectObject: IndirectObject
  let directObject: DirectObject

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      subject: subject._resolveArgument(.subjective, in: environment),
      indirectObject: indirectObject._resolveArgument(.objective, in: environment),
      object: directObject._resolveArgument(.objective, in: environment)
    )
  }
}

/// 第5文型。主語 + 動詞 + 目的語 + 補語: She made him happy. / She watched him open the box.
public struct SVOC<Subject: Argument, Object: Argument, C: Complement>: SentencePattern {
  let subject: Subject
  let object: Object
  let complement: C

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(
      subject: subject._resolveArgument(.subjective, in: environment),
      object: object._resolveArgument(.objective, in: environment),
      complement: complement._resolveComplement(in: environment)
    )
  }
}

// MARK: - 補語

/// 補語になれるもの。形容詞、名詞句、動詞の原形です。
///
/// - 正: `She is happy.` / `She is a teacher.` / `She watched him go.`
/// - 誤: `She looks happily.` → 副詞は補語にならない
public protocol Complement: Sendable {
  func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement
}

/// 名詞の補語: She is a teacher. / What is it?
public struct NounComplement<Noun: Argument>: Complement {
  let noun: Noun

  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement {
    .phrase(noun._resolveArgument(.objective, in: environment))
  }
}

/// 原形不定詞。to の付かない不定詞で、知覚動詞や使役動詞の補語になります: watch him **open** it
public struct BareInfinitive<Content: Clause>: Complement {
  let content: Content

  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement {
    .bareInfinitive(content._resolve(in: environment.innerClause()))
  }
}
