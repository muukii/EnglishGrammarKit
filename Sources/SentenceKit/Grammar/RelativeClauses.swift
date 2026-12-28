/// who を使える相手。人だけです。
///
/// - 正: `the man who left`
/// - 誤: `the phone who he left`
public protocol TakesWho: ReferentKind {}
extension Person: TakesWho {}
@available(*, unavailable, message: "who は人に使います。物には which か that を使います")
extension Thing: TakesWho {}

/// which を使える相手。人以外です。
///
/// - 正: `the phone which he left`
/// - 誤: `the man which left`
public protocol TakesWhich: ReferentKind {}
extension Thing: TakesWhich {}
@available(*, unavailable, message: "which は物に使います。人には who か that を使います")
extension Person: TakesWhich {}

/// 関係代名詞を省略できる節。主語以外が空いた節だけです。
///
/// - 正: `the phone he left`（目的格の省略）
/// - 誤: `The man left is busy.` → The man who left（主格は省略できない）
public protocol AllowsOmittedPronoun: Incomplete {}
extension MissingObject: AllowsOmittedPronoun {}
extension MissingComplement: AllowsOmittedPronoun {}
@available(*, unavailable, message: "主格の関係代名詞は省略できません: the man who left")
extension MissingSubject: AllowsOmittedPronoun {}

/// 関係代名詞を言わないことを表します。
public enum OmittedPronoun: Sendable { case omitted }

// クロージャが受け取る Gap は、先行詞が抜けたあとの場所です。節の中でちょうど1回使います。
// 付けられるのは、限定詞まで決まった名詞句だけです。
extension NounPhrase where Form: DescribableForm, Form: ArgumentForm {

  /// that で説明します。人にも物にも使えます。
  ///
  /// - 正: `phone.the().that { Leave(subject: he, object: $0) }` → the phone that he left
  /// - 誤: `phone.the().that { _ in Leave(subject: he, object: it) }` → the phone that he left it
  public func that<C: Clause>(_ clause: (Gap<Self>) -> C) -> some NounPhrase<Form, Number, Referent>
  where C.Saturation: Incomplete, C.Saturation.Missing == Self {
    relative(pronoun: "that", clause(Gap()))
  }

  /// 関係代名詞を省略します: the phone he left
  public func that<C: Clause>(
    _: OmittedPronoun,
    _ clause: (Gap<Self>) -> C
  ) -> some NounPhrase<Form, Number, Referent>
  where C.Saturation: AllowsOmittedPronoun, C.Saturation.Missing == Self {
    relative(pronoun: nil, clause(Gap()))
  }

  /// who で説明します: the man who left
  public func who<C: Clause>(_ clause: (Gap<Self>) -> C) -> some NounPhrase<Form, Number, Referent>
  where Referent: TakesWho, C.Saturation: Incomplete, C.Saturation.Missing == Self {
    relative(pronoun: "who", clause(Gap()))
  }

  /// which で説明します: the phone which he left
  public func which<C: Clause>(_ clause: (Gap<Self>) -> C) -> some NounPhrase<Form, Number, Referent>
  where Referent: TakesWhich, C.Saturation: Incomplete, C.Saturation.Missing == Self {
    relative(pronoun: "which", clause(Gap()))
  }

  private func relative(
    pronoun: String?,
    _ clause: some Clause
  ) -> some NounPhrase<Form, Number, Referent> {
    attaching(Form.self) { phrase, environment in
      let inner = environment.relativeClause(antecedent: phrase.agreement)
      phrase.relativeClauses.append(
        ResolvedRelativeClause(pronoun: pronoun, clause: clause._resolve(in: inner))
      )
    }
  }
}

// MARK: - 空いた場所がない節

extension NounPhrase where Form: DescribableForm, Form: ArgumentForm {
  @available(*, unavailable, message: "節に空いた場所がありません。the phone that he left it のように、二重に書いていませんか")
  public func that<C: Clause>(_ clause: (Gap<Self>) -> C) -> some NounPhrase<Form, Number, Referent>
  where C.Saturation == Complete { self }

  @available(*, unavailable, message: "節に空いた場所がありません。the phone he left it のように、二重に書いていませんか")
  public func that<C: Clause>(
    _: OmittedPronoun,
    _ clause: (Gap<Self>) -> C
  ) -> some NounPhrase<Form, Number, Referent>
  where C.Saturation == Complete { self }

  @available(*, unavailable, message: "節に空いた場所がありません。the man who she saw him のように、二重に書いていませんか")
  public func who<C: Clause>(_ clause: (Gap<Self>) -> C) -> some NounPhrase<Form, Number, Referent>
  where C.Saturation == Complete { self }

  @available(*, unavailable, message: "節に空いた場所がありません。the phone which he left it のように、二重に書いていませんか")
  public func which<C: Clause>(_ clause: (Gap<Self>) -> C) -> some NounPhrase<Form, Number, Referent>
  where C.Saturation == Complete { self }
}

// MARK: - 別の名詞の場所を使っている節

extension NounPhrase where Form: DescribableForm, Form: ArgumentForm {
  @available(*, unavailable, message: "この節では、外側の名詞の空いた場所を使っています。すぐ前の名詞の場所を使います")
  public func that<C: Clause>(_ clause: (Gap<Self>) -> C) -> some NounPhrase<Form, Number, Referent>
  where C.Saturation: Incomplete { self }

  @available(*, unavailable, message: "この節では、外側の名詞の空いた場所を使っています。すぐ前の名詞の場所を使います")
  public func who<C: Clause>(_ clause: (Gap<Self>) -> C) -> some NounPhrase<Form, Number, Referent>
  where Referent: TakesWho, C.Saturation: Incomplete { self }

  @available(*, unavailable, message: "この節では、外側の名詞の空いた場所を使っています。すぐ前の名詞の場所を使います")
  public func which<C: Clause>(_ clause: (Gap<Self>) -> C) -> some NounPhrase<Form, Number, Referent>
  where Referent: TakesWhich, C.Saturation: Incomplete { self }
}
