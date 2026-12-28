// 準動詞。動詞句が、名詞や形容詞、副詞のように働く形です。
//
//     let gifts = Gift().plural()
//
//     Buy(object: gifts)                動詞句      まだ形が決まっていない
//     Gerund(Buy(object: gifts))        動名詞      buying gifts
//     ToInfinitive(Buy(object: gifts))  to 不定詞   to buy gifts
//     Watch(object: He(), complement: Buy(object: gifts))  原形不定詞  watch him buy gifts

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
/// Want(subject: She(), object: ToInfinitive(Buy(object: Gift().a())))
/// // 形容詞的用法
/// Buy(subject: She(), object: Book().a().to { Read(object: $0) })
/// // 副詞的用法
/// Come(subject: She()).purpose(See(object: He()))
/// ```
///
/// - 正: `She wants to buy a gift.`
/// - 誤: `She talked about to buy a gift.` → 前置詞の後ろは動名詞にする
public struct ToInfinitive<Content: VerbHeaded>: VerbalPhrase, Nominal, Adjectival, Adverbial, Complement {
  public typealias Number = Singular
  public typealias Referent = Thing

  let content: Content

  /// 動詞句を to 不定詞にします: to buy gifts
  public init(_ content: Content) where Content: VerbPhrase { self.content = content }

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
  /// - 正: `Come(subject: She()).purpose(See(object: He()))`
  public func purpose<C: VerbPhrase>(_ phrase: C) -> ModifiedVerb<Self, ToInfinitive<C>> {
    modified(ToInfinitive(phrase))
  }
}

extension NounPhrase where Form: DescribableForm {
  /// to 不定詞で説明します（形容詞的用法）: a book **to read**, a friend **to help me**
  ///
  /// クロージャが受け取る ``Gap`` は、前の名詞が抜けたあとの場所です。目的語にも主語にもできます。
  ///
  /// - 正: `Book().a().to { Read(object: $0) }` → a book to read
  /// - 誤: `Book().a().to { _ in Read(object: It()) }` → a book to read it
  public func to<C: VerbHeaded>(_ phrase: (Gap<Self>) -> C) -> ModifiedNoun<Self, ToInfinitive<C>>
  where C.Saturation: IncompleteInfinitive, C.Saturation.Missing == Self {
    modified(ToInfinitive(modifier: phrase(Gap())))
  }

  @available(*, unavailable, message: "空いた場所がありません。a book to read it のように、二重に書いていませんか")
  public func to<C: VerbHeaded>(_ phrase: (Gap<Self>) -> C) -> Self where C.Saturation == Subjectless { self }

  @available(*, unavailable, message: "名詞にかかる to 不定詞に、主語や時制は付きません。主語を書くなら that を使います")
  public func to<C: VerbHeaded>(_ phrase: (Gap<Self>) -> C) -> Self where C.Saturation: HasSubject { self }
}

// MARK: - 動名詞

/// 動名詞。動詞句が、名詞の働きをする形です: buying gifts
///
/// 主語にも、目的語にも、前置詞の目的語にもなります。後ろに複数形があっても、単数として扱います。
///
/// - 正: `Buying gifts is stressful.` / `She talked about buying gifts.`
/// - 誤: `Buying gifts are stressful.` / `She talked about buy gifts.`
public struct Gerund<Content: VerbPhrase>: VerbalPhrase, PrepositionObject, Nominal, Complement {
  public typealias Number = Singular
  public typealias Referent = Thing

  let content: Content

  /// 動詞句を動名詞にします: buying gifts
  public init(_ content: Content) { self.content = content }

  public func _resolveArgument(
    _ grammaticalCase: _GrammaticalCase, in environment: _GrammarEnvironment
  ) -> _ResolvedNounPhrase {
    _ResolvedNounPhrase(
      head: .gerund(content._resolve(in: environment.innerClause())), agreement: .thirdSingular)
  }
}

extension Gerund {
  @available(*, unavailable, message: "目的語などを取る動名詞に、冠詞は付きません")
  public func the() -> Self { self }
  @available(*, unavailable, message: "目的語などを取る動名詞に、冠詞は付きません")
  public func a() -> Self { self }
}

// MARK: - 原形不定詞

/// 原形不定詞。to の付かない不定詞で、知覚動詞や使役動詞の補語になります: watch him **open** it
///
/// - 正: `She watched him open it.`
/// - 誤: `She watched him to open it.`
public struct BareInfinitive<Content: VerbPhrase>: VerbalPhrase, Complement {
  let content: Content

  public func _resolveComplement(in environment: _GrammarEnvironment) -> _ResolvedComplement {
    .bareInfinitive(content._resolve(in: environment.innerClause()))
  }
}

// MARK: - 形式主語

extension VerbFrame where Head: TakesFormalSubject {
  /// It is great to watch movies. 本当の主語を後ろに回して、形式主語の it を前に置きます。
  public init<A: DescribesAction, C: VerbPhrase>(subject: FormalIt, complement: A, to realSubject: C)
  where Pattern == FormalSVC<A, C>, Saturation == Complete {
    self.init(FormalSVC(complement: complement, realSubject: ToInfinitive(realSubject)))
  }

  @available(*, unavailable, message: "「〜することは…だ」の主語は、形式主語の FormalIt() です: It is great to …")
  public init<S: NounPhrase, A: Adjective, C: VerbPhrase>(subject: S, complement: A, to realSubject: C)
  where Pattern == FormalSVC<A, C>, Saturation == Complete { fatalError() }
}
