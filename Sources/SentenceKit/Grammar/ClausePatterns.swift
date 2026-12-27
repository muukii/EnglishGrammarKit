/// 動詞に、必要な主語・目的語・補語を渡した節。
///
/// どの `init` が使えるかは、動詞が準拠している protocol で決まります。
///
/// | 文型 | 動詞 | 引数 |
/// |---|---|---|
/// | 第1文型 SV | ``IntransitiveVerb`` | `subject:` |
/// | 第2文型 SVC | ``LinkingVerb`` | `subject:complement:` |
/// | 第3文型 SVO | ``TransitiveVerb`` | `subject:object:` |
/// | 第4文型 SVOO | ``DitransitiveVerb`` | `subject:indirectObject:directObject:` |
/// | 第4文型を第3文型に | ``GiveTypeVerb`` | `subject:object:to:` |
/// | 第5文型 SVOC | ``ComplexTransitiveVerb`` | `subject:object:complement:` |
/// | 前置詞で相手を取る | ``PrepositionalVerb`` | `subject:to:` / `for:` / `at:` |
/// | 場所も必要 | ``PlacementVerb`` | `subject:object:place:` |
public struct VerbClause<Head: Verb, Saturation: SentenceKit.Saturation>: Clause {

  enum Argument: Sendable {
    case phrase(any NounPhrase)
    case gap

    func resolve(
      _ grammaticalCase: GrammaticalCase,
      in environment: _GrammarEnvironment
    ) -> _ResolvedNounPhrase {
      switch self {
      case .phrase(let phrase): phrase._resolve(in: environment.argument(grammaticalCase))
      case .gap: .gap(in: environment)
      }
    }
  }

  enum Complement: Sendable {
    case adjective(AdjectiveLexeme)
    case phrase(Argument)
    case place(PlacePhrase)
  }

  let subject: Argument
  var indirectObject: Argument?
  var object: Argument?
  var complement: Complement?
  /// The preposition that the verb asks for, and its object: "to music" in "listen to music".
  var prepositionalObject: (preposition: PrepositionWord, object: Argument)?

  public var body: Self { self }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    _ResolvedClause(
      verb: Head.forms,
      subject: subject.resolve(.subjective, in: environment),
      indirectObject: indirectObject?.resolve(.objective, in: environment),
      object: object?.resolve(.objective, in: environment),
      complement: complement.map {
        switch $0 {
        case .adjective(let adjective): .adjective(adjective)
        case .phrase(let phrase): .phrase(phrase.resolve(.objective, in: environment))
        case .place(let place): .place(place.resolve(in: environment))
        }
      },
      prepositionalObject: prepositionalObject.map {
        ResolvedPrepositionalPhrase(
          preposition: $0.preposition,
          object: $0.object.resolve(.objective, in: environment)
        )
      },
      tense: environment.tense,
      polarity: environment.polarity,
      mood: environment.mood
    )
  }
}

// MARK: - 第1文型 SV

extension VerbClause where Head: IntransitiveVerb {
  /// She sleeps.
  public init<S: NounPhrase>(subject: S) where S.Form: ArgumentForm, Saturation == Complete {
    self.init(subject: .phrase(subject))
  }
  public init<A: Antecedent>(subject: Gap<A>) where Saturation == MissingSubject<A> {
    self.init(subject: .gap)
  }
}

// MARK: - 第2文型 SVC

extension VerbClause where Head: LinkingVerb {
  /// She looks happy.
  public init<S: NounPhrase, P: AdjectivePosition>(subject: S, complement: Adjective<P>)
  where S.Form: ArgumentForm, Saturation == Complete {
    self.init(subject: .phrase(subject), complement: .adjective(complement.lexeme))
  }
  public init<A: Antecedent, P: AdjectivePosition>(subject: Gap<A>, complement: Adjective<P>)
  where Saturation == MissingSubject<A> {
    self.init(subject: .gap, complement: .adjective(complement.lexeme))
  }
}

// 人どうしをつなぐときは、数をそろえます: They are teachers.
// 物をまとめて言うときは、そろわないこともあります: They are a team.
extension VerbClause where Head: NominalLinkingVerb {
  /// They are teachers. 人が人であると言うときは、単数・複数をそろえます。
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, S.Referent == Person, C.Referent == Person,
    S.Number == C.Number, Saturation == Complete
  {
    self.init(subject: .phrase(subject), complement: .phrase(.phrase(complement)))
  }
  /// They are a team. 補語が物なら、数はそろわなくてもかまいません。
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where S.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Thing, Saturation == Complete {
    self.init(subject: .phrase(subject), complement: .phrase(.phrase(complement)))
  }
  /// The problem is my friends. 主語が物なら、数はそろわなくてもかまいません。
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, S.Referent == Thing, C.Referent == Person,
    Saturation == Complete
  {
    self.init(subject: .phrase(subject), complement: .phrase(.phrase(complement)))
  }

  @available(*, unavailable, message: "主語の人が複数なら、補語も複数形にします: They are teachers.")
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, S.Referent == Person, C.Referent == Person,
    S.Number == Plural, C.Number == Singular, Saturation == Complete
  { fatalError() }

  @available(*, unavailable, message: "主語の人が単数なら、補語も単数にします: She is a teacher.")
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, S.Referent == Person, C.Referent == Person,
    S.Number == Singular, C.Number == Plural, Saturation == Complete
  { fatalError() }

  /// the men who are teachers
  public init<A: Antecedent, C: NounPhrase>(subject: Gap<A>, complement: C)
  where C.Form: ArgumentForm, A.Number == C.Number, C.Referent == Person, Saturation == MissingSubject<A> {
    self.init(subject: .gap, complement: .phrase(.phrase(complement)))
  }
  /// the men who are a team
  public init<A: Antecedent, C: NounPhrase>(subject: Gap<A>, complement: C)
  where C.Form: ArgumentForm, C.Referent == Thing, Saturation == MissingSubject<A> {
    self.init(subject: .gap, complement: .phrase(.phrase(complement)))
  }
  /// What is it?
  public init<S: NounPhrase, A: Antecedent>(subject: S, complement: Gap<A>)
  where S.Form: ArgumentForm, Saturation == MissingComplement<A> {
    self.init(subject: .phrase(subject), complement: .phrase(.gap))
  }
}

extension VerbClause where Head == BeVerb {
  /// The phone is on the table. 場所も be の補語のように使えます（SVA）。
  public init<S: NounPhrase>(subject: S, complement: PlacePhrase)
  where S.Form: ArgumentForm, Saturation == Complete {
    self.init(subject: .phrase(subject), complement: .place(complement))
  }
  public init<A: Antecedent>(subject: Gap<A>, complement: PlacePhrase) where Saturation == MissingSubject<A> {
    self.init(subject: .gap, complement: .place(complement))
  }
}

// MARK: - 第3文型 SVO

extension VerbClause where Head: TransitiveVerb {
  /// She likes music.
  public init<S: NounPhrase, O: NounPhrase>(subject: S, object: O)
  where S.Form: ArgumentForm, O.Form: ArgumentForm, Saturation == Complete {
    self.init(subject: .phrase(subject), object: .phrase(object))
  }
  public init<A: Antecedent, O: NounPhrase>(subject: Gap<A>, object: O)
  where O.Form: ArgumentForm, Saturation == MissingSubject<A> {
    self.init(subject: .gap, object: .phrase(object))
  }
  public init<S: NounPhrase, A: Antecedent>(subject: S, object: Gap<A>)
  where S.Form: ArgumentForm, Saturation == MissingObject<A> {
    self.init(subject: .phrase(subject), object: .gap)
  }

  @available(*, unavailable, message: "空いた場所は、1つの節に1つだけです")
  public init<A: Antecedent, B: Antecedent>(subject: Gap<A>, object: Gap<B>)
  where Saturation == MissingSubject<A> { fatalError() }
}

// MARK: - 第4文型 SVOO

extension VerbClause where Head: DitransitiveVerb {
  /// She gave him a book.
  public init<S: NounPhrase, I: NounPhrase, D: NounPhrase>(subject: S, indirectObject: I, directObject: D)
  where S.Form: ArgumentForm, I.Form: ArgumentForm, D.Form: DirectObjectForm, Saturation == Complete {
    self.init(
      subject: .phrase(subject), indirectObject: .phrase(indirectObject), object: .phrase(directObject))
  }
  public init<A: Antecedent, I: NounPhrase, D: NounPhrase>(
    subject: Gap<A>, indirectObject: I, directObject: D
  )
  where I.Form: ArgumentForm, D.Form: DirectObjectForm, Saturation == MissingSubject<A> {
    self.init(subject: .gap, indirectObject: .phrase(indirectObject), object: .phrase(directObject))
  }
  public init<S: NounPhrase, I: NounPhrase, A: Antecedent>(
    subject: S, indirectObject: I, directObject: Gap<A>
  )
  where S.Form: ArgumentForm, I.Form: ArgumentForm, Saturation == MissingObject<A> {
    self.init(subject: .phrase(subject), indirectObject: .phrase(indirectObject), object: .gap)
  }
}

// MARK: - 第4文型を第3文型に書き換えた形

extension VerbClause where Head: GiveTypeVerb {
  /// She gave a book to him.
  public init<S: NounPhrase, O: NounPhrase, R: NounPhrase>(subject: S, object: O, to recipient: R)
  where S.Form: ArgumentForm, O.Form: ArgumentForm, R.Form: ArgumentForm, Saturation == Complete {
    self.init(
      subject: .phrase(subject), object: .phrase(object), prepositionalObject: (.to, .phrase(recipient)))
  }
  public init<A: Antecedent, O: NounPhrase, R: NounPhrase>(subject: Gap<A>, object: O, to recipient: R)
  where O.Form: ArgumentForm, R.Form: ArgumentForm, Saturation == MissingSubject<A> {
    self.init(subject: .gap, object: .phrase(object), prepositionalObject: (.to, .phrase(recipient)))
  }
  public init<S: NounPhrase, A: Antecedent, R: NounPhrase>(subject: S, object: Gap<A>, to recipient: R)
  where S.Form: ArgumentForm, R.Form: ArgumentForm, Saturation == MissingObject<A> {
    self.init(subject: .phrase(subject), object: .gap, prepositionalObject: (.to, .phrase(recipient)))
  }
  public init<S: NounPhrase, O: NounPhrase, A: Antecedent>(subject: S, object: O, to recipient: Gap<A>)
  where S.Form: ArgumentForm, O.Form: ArgumentForm, Saturation == MissingObject<A> {
    self.init(subject: .phrase(subject), object: .phrase(object), prepositionalObject: (.to, .gap))
  }
}

// MARK: - 第5文型 SVOC

extension VerbClause where Head: ComplexTransitiveVerb {
  /// She made him happy.
  public init<S: NounPhrase, O: NounPhrase, P: AdjectivePosition>(
    subject: S, object: O, complement: Adjective<P>
  )
  where S.Form: ArgumentForm, O.Form: ArgumentForm, Saturation == Complete {
    self.init(
      subject: .phrase(subject), object: .phrase(object), complement: .adjective(complement.lexeme))
  }
  public init<A: Antecedent, O: NounPhrase, P: AdjectivePosition>(
    subject: Gap<A>, object: O, complement: Adjective<P>
  )
  where O.Form: ArgumentForm, Saturation == MissingSubject<A> {
    self.init(subject: .gap, object: .phrase(object), complement: .adjective(complement.lexeme))
  }
  public init<S: NounPhrase, A: Antecedent, P: AdjectivePosition>(
    subject: S, object: Gap<A>, complement: Adjective<P>
  )
  where S.Form: ArgumentForm, Saturation == MissingObject<A> {
    self.init(subject: .phrase(subject), object: .gap, complement: .adjective(complement.lexeme))
  }

  /// She made him a teacher. 補語が人なら、目的語と数をそろえます。
  public init<S: NounPhrase, O: NounPhrase, C: NounPhrase>(subject: S, object: O, complement: C)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Person,
    O.Number == C.Number, Saturation == Complete
  {
    self.init(
      subject: .phrase(subject), object: .phrase(object), complement: .phrase(.phrase(complement)))
  }
  /// She made them a team.
  public init<S: NounPhrase, O: NounPhrase, C: NounPhrase>(subject: S, object: O, complement: C)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Thing,
    Saturation == Complete
  {
    self.init(
      subject: .phrase(subject), object: .phrase(object), complement: .phrase(.phrase(complement)))
  }
  public init<A: Antecedent, O: NounPhrase, C: NounPhrase>(subject: Gap<A>, object: O, complement: C)
  where
    O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Person, O.Number == C.Number, Saturation == MissingSubject<A>
  {
    self.init(subject: .gap, object: .phrase(object), complement: .phrase(.phrase(complement)))
  }
  public init<S: NounPhrase, A: Antecedent, C: NounPhrase>(subject: S, object: Gap<A>, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Person, A.Number == C.Number, Saturation == MissingObject<A>
  {
    self.init(subject: .phrase(subject), object: .gap, complement: .phrase(.phrase(complement)))
  }
  public init<A: Antecedent, O: NounPhrase, C: NounPhrase>(subject: Gap<A>, object: O, complement: C)
  where
    O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Thing, Saturation == MissingSubject<A>
  {
    self.init(subject: .gap, object: .phrase(object), complement: .phrase(.phrase(complement)))
  }
  public init<S: NounPhrase, A: Antecedent, C: NounPhrase>(subject: S, object: Gap<A>, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Thing, Saturation == MissingObject<A>
  {
    self.init(subject: .phrase(subject), object: .gap, complement: .phrase(.phrase(complement)))
  }
}

// MARK: - 決まった前置詞で相手を取る

extension VerbClause where Head: PrepositionalVerb {
  private init(subject: Argument, prepositional object: Argument) {
    self.init(
      subject: subject, prepositionalObject: (preposition: Head.Preposition._word.value, object: object))
  }
}

extension VerbClause where Head: PrepositionalVerb, Head.Preposition == To {
  /// She listens to music.
  public init<S: NounPhrase, O: NounPhrase>(subject: S, to object: O)
  where S.Form: ArgumentForm, O.Form: ArgumentForm, Saturation == Complete {
    self.init(subject: .phrase(subject), prepositional: .phrase(object))
  }
  public init<A: Antecedent, O: NounPhrase>(subject: Gap<A>, to object: O)
  where O.Form: ArgumentForm, Saturation == MissingSubject<A> {
    self.init(subject: .gap, prepositional: .phrase(object))
  }
  public init<S: NounPhrase, A: Antecedent>(subject: S, to object: Gap<A>)
  where S.Form: ArgumentForm, Saturation == MissingObject<A> {
    self.init(subject: .phrase(subject), prepositional: .gap)
  }
}

extension VerbClause where Head: PrepositionalVerb, Head.Preposition == For {
  /// She waited for him.
  public init<S: NounPhrase, O: NounPhrase>(subject: S, for object: O)
  where S.Form: ArgumentForm, O.Form: ArgumentForm, Saturation == Complete {
    self.init(subject: .phrase(subject), prepositional: .phrase(object))
  }
  public init<A: Antecedent, O: NounPhrase>(subject: Gap<A>, for object: O)
  where O.Form: ArgumentForm, Saturation == MissingSubject<A> {
    self.init(subject: .gap, prepositional: .phrase(object))
  }
  public init<S: NounPhrase, A: Antecedent>(subject: S, for object: Gap<A>)
  where S.Form: ArgumentForm, Saturation == MissingObject<A> {
    self.init(subject: .phrase(subject), prepositional: .gap)
  }
}

extension VerbClause where Head: PrepositionalVerb, Head.Preposition == At {
  /// She looked at him.
  public init<S: NounPhrase, O: NounPhrase>(subject: S, at object: O)
  where S.Form: ArgumentForm, O.Form: ArgumentForm, Saturation == Complete {
    self.init(subject: .phrase(subject), prepositional: .phrase(object))
  }
  public init<A: Antecedent, O: NounPhrase>(subject: Gap<A>, at object: O)
  where O.Form: ArgumentForm, Saturation == MissingSubject<A> {
    self.init(subject: .gap, prepositional: .phrase(object))
  }
  public init<S: NounPhrase, A: Antecedent>(subject: S, at object: Gap<A>)
  where S.Form: ArgumentForm, Saturation == MissingObject<A> {
    self.init(subject: .phrase(subject), prepositional: .gap)
  }
}

// MARK: - 場所も必要

extension VerbClause where Head: PlacementVerb {
  /// She put the phone on the table.
  public init<S: NounPhrase, O: NounPhrase>(subject: S, object: O, place: PlacePhrase)
  where S.Form: ArgumentForm, O.Form: ArgumentForm, Saturation == Complete {
    self.init(subject: .phrase(subject), object: .phrase(object), complement: .place(place))
  }
  public init<A: Antecedent, O: NounPhrase>(subject: Gap<A>, object: O, place: PlacePhrase)
  where O.Form: ArgumentForm, Saturation == MissingSubject<A> {
    self.init(subject: .gap, object: .phrase(object), complement: .place(place))
  }
  public init<S: NounPhrase, A: Antecedent>(subject: S, object: Gap<A>, place: PlacePhrase)
  where S.Form: ArgumentForm, Saturation == MissingObject<A> {
    self.init(subject: .phrase(subject), object: .gap, complement: .place(place))
  }
}
