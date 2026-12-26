// 前置詞句。名詞に付ければ名詞に、節に付ければ動詞にかかります。
//
//     See(subject: I, object: man.the()).in(room.the())   // 部屋で見た
//     See(subject: I, object: man.the().in(room.the()))   // 部屋にいる男を見た
//
// 前置詞の後ろの代名詞は目的格になります: with him

/// 場所を表す前置詞句: on the table
///
/// be の補語や、put に必要な場所に使います。
///
/// - 正: `The phone is on the table.` / `She put it on the table.`
/// - 誤: `She put it on table.` → 可算名詞の単数に限定詞がない
public struct PlacePhrase: Sendable {
  let preposition: PrepositionWord
  let object: any NounPhrase

  func resolve(in environment: _GrammarEnvironment) -> ResolvedPrepositionalPhrase {
    ResolvedPrepositionalPhrase(preposition, object, in: environment)
  }

  public static func on<N: NounPhrase>(_ object: N) -> Self where N.Form: ArgumentForm {
    Self(preposition: .on, object: object)
  }
  public static func `in`<N: NounPhrase>(_ object: N) -> Self where N.Form: ArgumentForm {
    Self(preposition: .in, object: object)
  }
  public static func at<N: NounPhrase>(_ object: N) -> Self where N.Form: ArgumentForm {
    Self(preposition: .at, object: object)
  }
  /// at school
  public static func at(_ place: ActivityPlaceNoun) -> Self { Self(preposition: .at, object: place) }
}

// MARK: - 名詞にかかる

extension NounPhrase where Form: DescribableForm {
  public func on<N: NounPhrase>(_ object: N) -> some NounPhrase<Form, Number, Referent>
  where N.Form: ArgumentForm { prepositional(.on, object) }

  public func `in`<N: NounPhrase>(_ object: N) -> some NounPhrase<Form, Number, Referent>
  where N.Form: ArgumentForm { prepositional(.in, object) }

  public func at<N: NounPhrase>(_ object: N) -> some NounPhrase<Form, Number, Referent>
  where N.Form: ArgumentForm { prepositional(.at, object) }

  public func from<N: NounPhrase>(_ object: N) -> some NounPhrase<Form, Number, Referent>
  where N.Form: ArgumentForm { prepositional(.from, object) }

  public func with<N: NounPhrase>(_ object: N) -> some NounPhrase<Form, Number, Referent>
  where N.Form: ArgumentForm { prepositional(.with, object) }

  public func about<N: NounPhrase>(_ object: N) -> some NounPhrase<Form, Number, Referent>
  where N.Form: ArgumentForm { prepositional(.about, object) }

  private func prepositional(
    _ preposition: PrepositionWord,
    _ object: some NounPhrase
  ) -> some NounPhrase<Form, Number, Referent> {
    attaching(Form.self) { phrase, environment in
      phrase.prepositionalPhrases.append(ResolvedPrepositionalPhrase(preposition, object, in: environment))
    }
  }
}

// MARK: - 動詞にかかる

extension Clause {
  public func on<N: NounPhrase>(_ object: N) -> some Clause<Head, Saturation>
  where N.Form: ArgumentForm { prepositional(.on, object) }

  public func `in`<N: NounPhrase>(_ object: N) -> some Clause<Head, Saturation>
  where N.Form: ArgumentForm { prepositional(.in, object) }

  public func at<N: NounPhrase>(_ object: N) -> some Clause<Head, Saturation>
  where N.Form: ArgumentForm { prepositional(.at, object) }

  public func from<N: NounPhrase>(_ object: N) -> some Clause<Head, Saturation>
  where N.Form: ArgumentForm { prepositional(.from, object) }

  public func with<N: NounPhrase>(_ object: N) -> some Clause<Head, Saturation>
  where N.Form: ArgumentForm { prepositional(.with, object) }

  public func `for`<N: NounPhrase>(_ object: N) -> some Clause<Head, Saturation>
  where N.Form: ArgumentForm { prepositional(.for, object) }

  /// work at school
  public func at(_ place: ActivityPlaceNoun) -> some Clause<Head, Saturation> { prepositional(.at, place) }
  /// come from school
  public func from(_ place: ActivityPlaceNoun) -> some Clause<Head, Saturation> { prepositional(.from, place) }
}

extension Clause where Head: TakesTo {
  /// 行き先か受け手: went to the city / gave a book to him
  public func to<N: NounPhrase>(_ object: N) -> some Clause<Head, Saturation>
  where N.Form: ArgumentForm { prepositional(.to, object) }

  /// go to school
  public func to(_ place: ActivityPlaceNoun) -> some Clause<Head, Saturation> { prepositional(.to, place) }
}

extension Clause where Head: TakesAbout {
  /// 話題: talked about the movie
  public func about<N: NounPhrase>(_ object: N) -> some Clause<Head, Saturation>
  where N.Form: ArgumentForm { prepositional(.about, object) }
}

// MARK: - 目的語が空いた前置詞句
//
// the table that he left the phone on のように、前置詞だけが残ります。

extension Clause where Saturation == Complete {
  public func on<A: Antecedent>(_ gap: Gap<A>) -> some Clause<Head, MissingObject<A>> { stranded(.on, gap) }
  public func `in`<A: Antecedent>(_ gap: Gap<A>) -> some Clause<Head, MissingObject<A>> { stranded(.in, gap) }
  public func at<A: Antecedent>(_ gap: Gap<A>) -> some Clause<Head, MissingObject<A>> { stranded(.at, gap) }
  public func from<A: Antecedent>(_ gap: Gap<A>) -> some Clause<Head, MissingObject<A>> { stranded(.from, gap) }
  public func with<A: Antecedent>(_ gap: Gap<A>) -> some Clause<Head, MissingObject<A>> { stranded(.with, gap) }
  public func `for`<A: Antecedent>(_ gap: Gap<A>) -> some Clause<Head, MissingObject<A>> { stranded(.for, gap) }
}

extension Clause where Saturation == Complete, Head: TakesTo {
  public func to<A: Antecedent>(_ gap: Gap<A>) -> some Clause<Head, MissingObject<A>> { stranded(.to, gap) }
}

extension Clause where Saturation == Complete, Head: TakesAbout {
  public func about<A: Antecedent>(_ gap: Gap<A>) -> some Clause<Head, MissingObject<A>> {
    stranded(.about, gap)
  }
}
