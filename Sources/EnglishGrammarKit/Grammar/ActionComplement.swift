// be の後ろの、動詞の原形。主語の中の do が何をすることかを、後ろで明かします。
//
//     All (that) he did ▢  was  treat you
//     He did ▢                  ▢ = treat you
//
// 1つの文 He treated you. を2つに割って、言いたい所を後ろに回した形です（分裂文）。
// 骨組みは、ふつうの第2文型 SVC です。

/// do の目的語が空いた節で説明した、名詞句: all **he did** ▢
///
/// be の後ろに動詞の原形を置けるのは、主語がこの形のときだけです。
/// 空いた場所に入るのは「すること」なので、be の後ろで、それを原形で言えます。to を付けて言うこともできます。
///
/// - 正: `All he did was treat you.` / `All he did was to treat you.`
/// - 誤: `She is treat you.` → 主語に do がない
/// - 誤: `All he likes is treat you.` → 空いているのは do の目的語ではない
///
/// 用語: このパッケージの名前です。All he did was … のような分裂文（all-cleft）の、主語と動詞句です。
///
/// 出典: [Cleft sentence, Wikipedia](https://en.wikipedia.org/wiki/Cleft_sentence)、[Pseudo-cleft sentences, Grammaring](https://grammaring.com/node/356)
public protocol SubjectWithDo: Nominal {}

extension DescribedNoun: SubjectWithDo where Content: RefersToThing, Modifier: _LeavesActionOpen {}

/// A relative clause where the object of "do" is the gap.
public protocol _LeavesActionOpen: Adjectival {}
extension RelativeClause: _LeavesActionOpen where Content.Head == DoVerb, Content.Saturation: _LacksObject {}

public protocol _LacksObject: Incomplete {}
extension MissingObject: _LacksObject {}

/// do のある主語を待っている動詞句: `be treat you`
///
/// 主語にできるのは ``SubjectWithDo`` だけです。動名詞や to 不定詞にもできません。
///
/// - 正: `All he did was treat you.`
/// - 誤: `She is treat you.`
///
/// 用語: このパッケージの名前です。All he did was … のような分裂文（all-cleft）の、主語と動詞句です。
///
/// 出典: [Cleft sentence, Wikipedia](https://en.wikipedia.org/wiki/Cleft_sentence)、[Pseudo-cleft sentences, Grammaring](https://grammaring.com/node/356)
public enum NeedsSubjectWithDo: LacksSubject {
  public typealias WithSubject = Complete
}

@available(*, unavailable, message: "be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです: All he did was treat you.")
extension NeedsSubjectWithDo: _GapPredicateState {}

// MARK: - 述語が主語に求めること

/// "be treat you"
public enum _DoneAction: Sendable {}
@available(*, unavailable, message: "be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです: All he did was treat you.")
extension _DoneAction: _FitsOnePerson {}
@available(*, unavailable, message: "be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです: All he did was treat you.")
extension _DoneAction: _FitsManyPeople {}
@available(*, unavailable, message: "be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです: All he did was treat you.")
extension _DoneAction: _FitsThing {}
@available(*, unavailable, message: "be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです: All he did was treat you.")
extension _DoneAction: _FitsFormalIt {}

extension SubjectWithDo {
  /// All he did was treat you. 主語の do が何をすることかを、原形で続けます。
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<Self, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState, P.Predicate._SubjectDemand == _DoneAction { joined(with: phrase) }
}

extension _PredicateBuilder {
  // all he did was treat you
  public static func buildBlock<S: SubjectWithDo, P: VerbHeaded>(_ phrase: P) -> _Predicated<S, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState, P.Predicate._SubjectDemand == _DoneAction { _Predicated(phrase: phrase) }
}

// MARK: - be の中に、動詞の原形を書く

extension BeVerb {
  /// All he did was treat you.
  public func callAsFunction<S: Nominal, C: VerbPhrase>(subject: S, complement: C)
    -> VerbClause<S, Self, SVC<BareInfinitive<C>>, NeedsSubjectWithDo, Complete>
  where S: SubjectWithDo, C.Saturation == Subjectless, C.Aspect == SimpleAspect {
    clause(subject, SVC(complement: BareInfinitive(content: complement)))
  }

  @_disfavoredOverload
  @available(*, unavailable, message: "be の後ろに動詞の原形を置けるのは、主語の中に do があるときだけです: All he did was treat you.")
  public func callAsFunction<S: SubjectPosition, C: VerbPhrase>(subject: S, complement: C)
    -> VerbClause<S, Self, SVC<BareInfinitive<C>>, NeedsSubjectWithDo, Complete> { fatalError() }

  /// be treat you。主語にできるのは ``SubjectWithDo`` だけです。
  public func callAsFunction<C: VerbPhrase>(complement: C) -> VerbFrame<Self, SVC<BareInfinitive<C>>, NeedsSubjectWithDo>
  where C.Saturation == Subjectless, C.Aspect == SimpleAspect {
    phrase(SVC(complement: BareInfinitive(content: complement)))
  }
}

extension _PartsBuilder {
  // be treat you
  public static func buildBlock<C: VerbPhrase>(_ part: C) -> _Parts<BeVerb, SVC<BareInfinitive<C>>, NeedsSubjectWithDo>
  where C.Saturation == Subjectless, C.Aspect == SimpleAspect { _Parts(SVC(complement: BareInfinitive(content: part))) }
}
