// 主語から文を書く形。主語を決めてから、述語を続けます。
//
//     She().predicate(Buy(object: Phone().a().old())).tense(.past)
//     // She bought an old phone.

/// 主語の場所に置けるもの。名詞の働きをするもの（``Nominal``）か、空いた場所（``Gap``）です。
///
/// 用語: このパッケージの名前です。主語（subject）の場所を表します。
///
/// 出典: [Predicate (grammar), Wikipedia](https://en.wikipedia.org/wiki/Predicate_(grammar))
public protocol SubjectPosition: _Argument {
  /// この主語を置いた節の状態。ふつうは ``Complete``、空いた場所なら ``MissingSubject`` です。
  associatedtype ClauseState: Saturation
}

/// A subject with a meaning of its own: anything but the formal "it".
public protocol _OrdinarySubject: SubjectPosition {}
extension Gap: _OrdinarySubject {}
@available(*, unavailable, message: "形式主語の it には、本当の主語が必要です: FormalIt { Be { Great(); ToInfinitive { … } } }")
extension FormalIt: _OrdinarySubject {}

// MARK: - 述語が主語に求めること

// What a predicate asks of its subject. It follows from the complement.
public enum _AnySubject: Sendable {}
/// "be a teacher"
public enum _OnePerson: Sendable {}
/// "be teachers"
public enum _ManyPeople: Sendable {}
/// "be great to watch movies"
public enum _FormalSubject: Sendable {}

// 人どうしをつなぐときは、数をそろえます: They are teachers.
// 物をまとめて言うときは、そろわないこともあります: They are a team. / The problem is my friends.
public protocol _FitsOnePerson {}
extension _AnySubject: _FitsOnePerson {}
extension _OnePerson: _FitsOnePerson {}
@available(*, unavailable, message: "主語の人が単数なら、補語も単数にします: She is a teacher.")
extension _ManyPeople: _FitsOnePerson {}
@available(*, unavailable, message: "「〜することは…だ」の主語は、形式主語の FormalIt() です: It is great to …")
extension _FormalSubject: _FitsOnePerson {}

public protocol _FitsManyPeople {}
extension _AnySubject: _FitsManyPeople {}
extension _ManyPeople: _FitsManyPeople {}
@available(*, unavailable, message: "主語の人が複数なら、補語も複数形にします: They are teachers.")
extension _OnePerson: _FitsManyPeople {}
@available(*, unavailable, message: "「〜することは…だ」の主語は、形式主語の FormalIt() です: It is great to …")
extension _FormalSubject: _FitsManyPeople {}

public protocol _FitsThing {}
extension _AnySubject: _FitsThing {}
extension _OnePerson: _FitsThing {}
extension _ManyPeople: _FitsThing {}
@available(*, unavailable, message: "「〜することは…だ」の主語は、形式主語の FormalIt() です: It is great to …")
extension _FormalSubject: _FitsThing {}

public protocol _FitsFormalIt {}
extension _FormalSubject: _FitsFormalIt {}
@available(*, unavailable, message: "形式主語の it には、本当の主語が必要です: FormalIt { Be { Great(); ToInfinitive { … } } }")
extension _AnySubject: _FitsFormalIt {}
@available(*, unavailable, message: "形式主語の it には、本当の主語が必要です: FormalIt { Be { Great(); ToInfinitive { … } } }")
extension _OnePerson: _FitsFormalIt {}
@available(*, unavailable, message: "形式主語の it には、本当の主語が必要です: FormalIt { Be { Great(); ToInfinitive { … } } }")
extension _ManyPeople: _FitsFormalIt {}

// MARK: - 主語に述語を続ける

/// 主語に述語を続けた、まだ何も付いていない節。
///
/// 用語: このパッケージの名前です。文法では、ただの節です。
///
/// 出典: [Clause, Wikipedia](https://en.wikipedia.org/wiki/Clause)
public typealias PredicateClause<Subject: SubjectPosition, P: VerbHeaded, State: Saturation> =
  SubjectPredicate<UnstatedTense, Subject, P.Predicate, P.Polarity, P.Aspect, State>

extension SubjectPosition {
  func joined<P: VerbHeaded, State: Saturation>(with phrase: P) -> PredicateClause<Self, P, State> {
    SubjectPredicate(finiteness: UnstatedTense(), subject: self, predicate: phrase._structure.predicate)
  }
}

// There is one overload for each kind of subject, and the rules are conformances instead of more overloads.
// The overloads of nested predicates multiply, and with too many of them the compiler can't explain a mistake
// in a long sentence anymore.

extension Nominal {
  /// 述語を続けて、節にします。主語から文を書き始めるときの形です。
  ///
  /// 述語は、主語を書かない動詞句です。`Buy(subject: .she, object: …)` と書いても、同じ型になります。
  ///
  /// - 正: `She().predicate(Buy(object: Gift().a()))` → She buys a gift.
  /// - 誤: `Phone().predicate(Be(complement: .old))` → 可算名詞の単数は、まだ主語になれない
  @_disfavoredOverload
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<Self, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState, P.Predicate._SubjectDemand == _AnySubject { joined(with: phrase) }
}

extension Nominal where Referent == Person, Number == Singular {
  /// She is a teacher. 人が人であると言うときは、単数・複数をそろえます。
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<Self, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState, P.Predicate._SubjectDemand: _FitsOnePerson { joined(with: phrase) }
}

extension Nominal where Referent == Person, Number == Plural {
  /// They are teachers. / They are a team.
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<Self, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState, P.Predicate._SubjectDemand: _FitsManyPeople { joined(with: phrase) }
}

extension Nominal where Referent == Thing {
  /// The problem is my friends. 主語が物なら、数はそろわなくてもかまいません。
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<Self, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState, P.Predicate._SubjectDemand: _FitsThing { joined(with: phrase) }
}

extension Gap where Missing.Referent == Person, Missing.Number == Singular {
  /// 主語が空いた節にします: the man who `▢ left`
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<Self, P, MissingSubject<Missing>>
  where P.Saturation: _GapPredicateState, P.Predicate._SubjectDemand: _FitsOnePerson { joined(with: phrase) }
}

extension Gap where Missing.Referent == Person, Missing.Number == Plural {
  /// 主語が空いた節にします: the men who `▢ are teachers`
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<Self, P, MissingSubject<Missing>>
  where P.Saturation: _GapPredicateState, P.Predicate._SubjectDemand: _FitsManyPeople { joined(with: phrase) }
}

extension Gap where Missing.Referent == Thing {
  /// 主語が空いた節にします: the phone that `▢ is old`
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<Self, P, MissingSubject<Missing>>
  where P.Saturation: _GapPredicateState, P.Predicate._SubjectDemand: _FitsThing { joined(with: phrase) }
}

extension FormalIt {
  /// It is great to watch movies. 形式主語の後ろには、本当の主語まで書いた述語を続けます。
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<Self, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState, P.Predicate._SubjectDemand: _FitsFormalIt { joined(with: phrase) }
}

extension _BareSingular {
  @available(*, unavailable, message: "可算名詞の単数には a / the / my などが必要です")
  public func predicate<P: VerbHeaded>(_ phrase: P) -> PredicateClause<FormalIt, P, P.Saturation.WithSubject>
  where P.Saturation: _PredicateState { fatalError() }
}
