/// who を使える相手。人だけです。
///
/// - 正: `the man who left`
/// - 誤: `the phone who he left`
///
/// 用語: このパッケージの名前です。who と which の使い分けをもとにしています。名詞が指すものを referent（指示対象）と呼びます。
///
/// 出典: [Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)、[English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)
public protocol TakesWho: ReferentKind {}
extension Person: TakesWho {}
@available(*, unavailable, message: "who は人に使います。物には which か that を使います")
extension Thing: TakesWho {}

/// which を使える相手。人以外です。
///
/// - 正: `the phone which he left`
/// - 誤: `the man which left`
///
/// 用語: このパッケージの名前です。who と which の使い分けをもとにしています。名詞が指すものを referent（指示対象）と呼びます。
///
/// 出典: [Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)、[English determiners, Wikipedia](https://en.wikipedia.org/wiki/English_determiners)
public protocol TakesWhich: ReferentKind {}
extension Thing: TakesWhich {}
@available(*, unavailable, message: "which は物に使います。人には who か that を使います")
extension Person: TakesWhich {}

/// 関係代名詞を省略できる節。主語以外が空いた節だけです。
///
/// - 正: `the phone he left`（目的格の省略）
/// - 誤: `The man left is busy.` → The man who left（主格は省略できない）
///
/// 用語: このパッケージの名前です。関係代名詞の省略です。言わない関係代名詞を zero relative pronoun、その節を contact clause とも呼びます。
///
/// 出典: [English relative clauses, Wikipedia](https://en.wikipedia.org/wiki/English_relative_clauses)、[Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)
public protocol AllowsOmittedPronoun: Incomplete {}
extension MissingObject: AllowsOmittedPronoun {}
extension MissingComplement: AllowsOmittedPronoun {}
extension MissingPrepositionObject: AllowsOmittedPronoun where Base == Complete {}
@available(*, unavailable, message: "主格の関係代名詞は省略できません: the man who left")
extension MissingSubject: AllowsOmittedPronoun {}

/// 関係代名詞。言わないこともあるので、``OmittedPronoun`` も入れています。
///
/// 用語: relative pronoun（関係代名詞）。文法の用語です。
///
/// 出典: [Pronoun, Wikipedia](https://en.wikipedia.org/wiki/Pronoun)、[Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)
public protocol RelativePronoun: Word {
  static var _word: String? { get }
}

/// 関係代名詞の that。人にも物にも使えます。
///
/// 用語: このパッケージの名前です。関係代名詞（relative pronoun）の1つです。
///
/// 出典: [Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)
public enum RelativeThat: RelativePronoun { public static let _word: String? = "that" }
/// 関係代名詞の who。人に使います。
///
/// 用語: このパッケージの名前です。関係代名詞（relative pronoun）の1つです。
///
/// 出典: [Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)
public enum RelativeWho: RelativePronoun { public static let _word: String? = "who" }
/// 関係代名詞の which。物に使います。
///
/// 用語: このパッケージの名前です。関係代名詞（relative pronoun）の1つです。
///
/// 出典: [Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)
public enum RelativeWhich: RelativePronoun { public static let _word: String? = "which" }
/// 言わない関係代名詞。
///
/// 用語: このパッケージの名前です。関係代名詞の省略です。言わない関係代名詞を zero relative pronoun、その節を contact clause とも呼びます。
///
/// 出典: [English relative clauses, Wikipedia](https://en.wikipedia.org/wiki/English_relative_clauses)、[Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)
public enum OmittedPronoun: RelativePronoun {
  case omitted
  public static let _word: String? = nil
}

/// 関係代名詞の節（関係詞節）。形は従属節で、形容詞の働きをします: the phone **that he left**
///
/// 節の中では、先行詞にあたる場所が空きます。
///
/// - 正: `the phone that he left`
/// - 誤: `the phone that he left it`
///
/// 用語: relative clause（関係詞節、関係代名詞の節）。文法の用語です。
///
/// 出典: [Relative clause, Wikipedia](https://en.wikipedia.org/wiki/Relative_clause)、[Relative pronouns and relative clauses, British Council](https://learnenglish.britishcouncil.org/free-resources/grammar/english-grammar-reference/relative-pronouns-relative-clauses)
public struct RelativeClause<Pronoun: RelativePronoun, Content: Clause>: Clause, Adjectival {
  public typealias Head = Content.Head
  public typealias Saturation = Subordinate
  public typealias Finiteness = Content.Finiteness
  public typealias Polarity = Content.Polarity
  public typealias Aspect = Content.Aspect
  public typealias Subject = Content.Subject
  public typealias Predicate = Content.Predicate

  let content: Content

  public var body: Self { self }

  public var _structure: SubjectPredicate<Finiteness, Subject, Predicate, Polarity, Aspect, Subordinate> {
    let structure = content._structure
    return SubjectPredicate(
      finiteness: structure.finiteness, subject: structure.subject, predicate: structure.predicate)
  }

  public func _attach(to phrase: inout _ResolvedNounPhrase, in environment: _GrammarEnvironment) {
    let inner = environment.relativeClause(antecedent: phrase.agreement)
    phrase.relativeClauses.append(
      ResolvedRelativeClause(pronoun: Pronoun._word, clause: content._resolve(in: inner)))
  }
}

// クロージャが受け取る Gap は、先行詞が抜けたあとの場所です。節の中でちょうど1回使います。
// 付けられるのは、限定詞まで決まった名詞句だけです。
extension NounPhrase where Form: DescribableForm {

  /// that で説明します。人にも物にも使えます。
  ///
  /// - 正: the phone that he left
  ///
  ///   ```swift
  ///   The {
  ///     Phone()
  ///   }
  ///   .that { phone in
  ///     He {
  ///       Leave {
  ///         phone
  ///       }
  ///     }
  ///   }
  ///   ```
  /// - 誤: the phone that he left it
  ///
  ///   ```swift
  ///   The {
  ///     Phone()
  ///   }
  ///   .that { _ in
  ///     He {
  ///       Leave {
  ///         It()
  ///       }
  ///     }
  ///   }
  ///   ```
  public func that<C: Clause>(_ clause: (Gap<Self>) -> C) -> DescribedNoun<Self, RelativeClause<RelativeThat, C>>
  where C.Saturation: Incomplete, C.Saturation.Missing == Self {
    described(RelativeClause(content: clause(Gap())))
  }

  /// 関係代名詞を省略します: the phone he left
  public func that<C: Clause>(
    _: OmittedPronoun,
    _ clause: (Gap<Self>) -> C
  ) -> DescribedNoun<Self, RelativeClause<OmittedPronoun, C>>
  where C.Saturation: AllowsOmittedPronoun, C.Saturation.Missing == Self {
    described(RelativeClause(content: clause(Gap())))
  }

  /// who で説明します: the man who left
  public func who<C: Clause>(_ clause: (Gap<Self>) -> C) -> DescribedNoun<Self, RelativeClause<RelativeWho, C>>
  where Referent: TakesWho, C.Saturation: Incomplete, C.Saturation.Missing == Self {
    described(RelativeClause(content: clause(Gap())))
  }

  /// which で説明します: the phone which he left
  public func which<C: Clause>(_ clause: (Gap<Self>) -> C) -> DescribedNoun<Self, RelativeClause<RelativeWhich, C>>
  where Referent: TakesWhich, C.Saturation: Incomplete, C.Saturation.Missing == Self {
    described(RelativeClause(content: clause(Gap())))
  }
}

// MARK: - 空いた場所がない節

extension NounPhrase where Form: DescribableForm {
  @available(*, unavailable, message: "節に空いた場所がありません。the phone that he left it のように、二重に書いていませんか")
  public func that<C: Clause>(_ clause: (Gap<Self>) -> C) -> Self
  where C.Saturation: Statement { self }

  @available(*, unavailable, message: "節に空いた場所がありません。the phone he left it のように、二重に書いていませんか")
  public func that<C: Clause>(
    _: OmittedPronoun,
    _ clause: (Gap<Self>) -> C
  ) -> Self
  where C.Saturation: Statement { self }

  @available(*, unavailable, message: "節に空いた場所がありません。the man who she saw him のように、二重に書いていませんか")
  public func who<C: Clause>(_ clause: (Gap<Self>) -> C) -> Self
  where C.Saturation: Statement { self }

  @available(*, unavailable, message: "節に空いた場所がありません。the phone which he left it のように、二重に書いていませんか")
  public func which<C: Clause>(_ clause: (Gap<Self>) -> C) -> Self
  where C.Saturation: Statement { self }
}

// MARK: - 別の名詞の場所を使っている節

extension NounPhrase where Form: DescribableForm {
  @available(*, unavailable, message: "この節では、外側の名詞の空いた場所を使っています。すぐ前の名詞の場所を使います")
  public func that<C: Clause>(_ clause: (Gap<Self>) -> C) -> Self
  where C.Saturation: Incomplete { self }

  @available(*, unavailable, message: "この節では、外側の名詞の空いた場所を使っています。すぐ前の名詞の場所を使います")
  public func who<C: Clause>(_ clause: (Gap<Self>) -> C) -> Self
  where Referent: TakesWho, C.Saturation: Incomplete { self }

  @available(*, unavailable, message: "この節では、外側の名詞の空いた場所を使っています。すぐ前の名詞の場所を使います")
  public func which<C: Clause>(_ clause: (Gap<Self>) -> C) -> Self
  where Referent: TakesWhich, C.Saturation: Incomplete { self }
}
