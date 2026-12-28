// 文型。動詞の周りに、ないと文が壊れるものがどう並ぶかです。
//
// 5文型に、場所などの前置詞句（A）が必要な形を足しています。7文型で分ける文法書の SVA と SVOA です。

/// 文型。節の型を見ると、どの文型に何が入っているかが分かります。
///
/// ```swift
/// Like(subject: She(), object: Music())
/// // VerbFrame<LikeVerb, SVO<She, Music>, Complete>
/// ```
public protocol SentencePattern: Sendable {
  func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments
}

/// 第1文型。主語 + 動詞: She sleeps.
public struct SV<Subject: _Argument>: SentencePattern {
  let subject: Subject

  public func _arguments(in environment: _GrammarEnvironment) -> _ResolvedArguments {
    _ResolvedArguments(subject: subject._resolveArgument(.subjective, in: environment))
  }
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
public struct Place<P: PlacePhrase>: _RequiredPhrase {
  let phrase: P

  public func _resolveRequired(in environment: _GrammarEnvironment) -> _ResolvedRequiredPhrase {
    var required = phrase._resolveRequired(in: environment)
    required.role = .place
    return required
  }
}

/// 第1文型に、必要な前置詞句が付いた形: She listens to music. / The phone is on the table.
public struct SVA<Subject: _Argument, Phrase: _RequiredPhrase>: SentencePattern {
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
public struct SVC<Subject: _Argument, C: _ComplementPosition>: SentencePattern {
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
public struct FormalSVC<C: _ComplementPosition, RealSubject: VerbPhrase>: SentencePattern {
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
public struct SVO<Subject: _Argument, Object: _Argument>: SentencePattern {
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
public struct SVOA<Subject: _Argument, Object: _Argument, Phrase: _RequiredPhrase>: SentencePattern {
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
public struct SVOO<Subject: _Argument, IndirectObject: _Argument, DirectObject: _Argument>: SentencePattern {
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
public struct SVOC<Subject: _Argument, Object: _Argument, C: _ComplementPosition>: SentencePattern {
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
