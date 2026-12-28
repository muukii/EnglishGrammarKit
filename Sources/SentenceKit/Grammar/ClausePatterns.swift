/// 動詞に、必要な主語・目的語・補語を渡した節。
///
/// - `Head`: 動詞
/// - `Pattern`: 文型と、そこに入っているもの（``SentencePattern``）
/// - `Saturation`: 必要なものがそろっているか
///
/// どの `init` が使えるかは、動詞が準拠している protocol で決まります。
///
/// | 文型 | 型 | 動詞 | 引数 |
/// |---|---|---|---|
/// | 第1文型 SV | ``SV`` | ``IntransitiveVerb`` | `subject:` |
/// | 第2文型 SVC | ``SVC`` | ``LinkingVerb`` | `subject:complement:` |
/// | 第3文型 SVO | ``SVO`` | ``TransitiveVerb`` | `subject:object:` |
/// | 第4文型 SVOO | ``SVOO`` | ``DitransitiveVerb`` | `subject:indirectObject:directObject:` |
/// | 第4文型を第3文型に | ``SVOA`` | ``GiveTypeVerb`` | `subject:object:to:` |
/// | 第5文型 SVOC | ``SVOC`` | ``ComplexTransitiveVerb`` | `subject:object:complement:` |
/// | 第5文型で C が原形 | ``SVOC`` | ``TakesBareInfinitive`` | `subject:object:complement:` |
/// | 形式主語 | ``FormalSVC`` | ``TakesFormalSubject`` | `subject: FormalIt(), complement:to:` |
/// | 前置詞で相手を取る | ``SVA`` | ``PrepositionalVerb`` | `subject:to:` / `for:` / `at:` |
/// | 場所も必要 | ``SVOA`` | ``PlacementVerb`` | `subject:object:place:` |
///
/// どの文型も、`subject:` を書かなければ ``Subjectless`` の節になります。
public struct VerbClause<Head: Verb, Pattern: SentencePattern, Saturation: SentenceKit.Saturation>: _PrimitiveClause {
  let pattern: Pattern

  init(_ pattern: Pattern) { self.pattern = pattern }

  public func _resolve(in environment: _GrammarEnvironment) -> _ResolvedClause {
    _ResolvedClause(verb: Head.forms, arguments: pattern._arguments(in: environment), in: environment)
  }
}

// MARK: - 第1文型 SV

extension VerbClause where Head: IntransitiveVerb {
  /// She sleeps.
  public init<S: NounPhrase>(subject: S)
  where
    S.Form: ArgumentForm,
    Pattern == SV<S>, Saturation == Complete
  { self.init(SV(subject: subject)) }
  /// the man who sleeps
  public init<A: Antecedent>(subject: Gap<A>)
  where
    Pattern == SV<Gap<A>>, Saturation == MissingSubject<A>
  { self.init(SV(subject: subject)) }
  /// to sleep / sleeping
  public init()
  where
    Pattern == SV<Unspoken>, Saturation == Subjectless
  { self.init(SV(subject: Unspoken())) }
}

// MARK: - 第2文型 SVC

extension VerbClause where Head: LinkingVerb {
  /// She looks happy.
  public init<S: NounPhrase, C: Adjective>(subject: S, complement: C)
  where
    S.Form: ArgumentForm,
    Pattern == SVC<S, C>, Saturation == Complete
  { self.init(SVC(subject: subject, complement: complement)) }
  /// the man who looks happy
  public init<A: Antecedent, C: Adjective>(subject: Gap<A>, complement: C)
  where
    Pattern == SVC<Gap<A>, C>, Saturation == MissingSubject<A>
  { self.init(SVC(subject: subject, complement: complement)) }
  /// to be happy / being happy
  public init<C: Adjective>(complement: C)
  where
    Pattern == SVC<Unspoken, C>, Saturation == Subjectless
  { self.init(SVC(subject: Unspoken(), complement: complement)) }
}

// 人どうしをつなぐときは、数をそろえます: They are teachers.
// 物をまとめて言うときは、そろわないこともあります: They are a team.
extension VerbClause where Head: NominalLinkingVerb {
  /// They are teachers. 人が人であると言うときは、単数・複数をそろえます。
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, S.Referent == Person, C.Referent == Person, S.Number == C.Number,
    Pattern == SVC<S, NounComplement<C>>, Saturation == Complete
  { self.init(SVC(subject: subject, complement: NounComplement(noun: complement))) }
  /// They are a team. 補語が物なら、数はそろわなくてもかまいません。
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Thing,
    Pattern == SVC<S, NounComplement<C>>, Saturation == Complete
  { self.init(SVC(subject: subject, complement: NounComplement(noun: complement))) }
  /// The problem is my friends. 主語が物なら、数はそろわなくてもかまいません。
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, S.Referent == Thing, C.Referent == Person,
    Pattern == SVC<S, NounComplement<C>>, Saturation == Complete
  { self.init(SVC(subject: subject, complement: NounComplement(noun: complement))) }
  @available(*, unavailable, message: "主語の人が複数なら、補語も複数形にします: They are teachers.")
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, S.Referent == Person, C.Referent == Person, S.Number == Plural, C.Number == Singular,
    Pattern == SVC<S, NounComplement<C>>, Saturation == Complete
  { fatalError() }
  @available(*, unavailable, message: "主語の人が単数なら、補語も単数にします: She is a teacher.")
  public init<S: NounPhrase, C: NounPhrase>(subject: S, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, S.Referent == Person, C.Referent == Person, S.Number == Singular, C.Number == Plural,
    Pattern == SVC<S, NounComplement<C>>, Saturation == Complete
  { fatalError() }
  /// the men who are teachers
  public init<A: Antecedent, C: NounPhrase>(subject: Gap<A>, complement: C)
  where
    C.Form: ArgumentForm, A.Number == C.Number, C.Referent == Person,
    Pattern == SVC<Gap<A>, NounComplement<C>>, Saturation == MissingSubject<A>
  { self.init(SVC(subject: subject, complement: NounComplement(noun: complement))) }
  /// the men who are a team
  public init<A: Antecedent, C: NounPhrase>(subject: Gap<A>, complement: C)
  where
    C.Form: ArgumentForm, C.Referent == Thing,
    Pattern == SVC<Gap<A>, NounComplement<C>>, Saturation == MissingSubject<A>
  { self.init(SVC(subject: subject, complement: NounComplement(noun: complement))) }
  /// What is it?
  public init<S: NounPhrase, A: Antecedent>(subject: S, complement: Gap<A>)
  where
    S.Form: ArgumentForm,
    Pattern == SVC<S, NounComplement<Gap<A>>>, Saturation == MissingComplement<A>
  { self.init(SVC(subject: subject, complement: NounComplement(noun: complement))) }
  /// to be a teacher / being a teacher
  public init<C: NounPhrase>(complement: C)
  where
    C.Form: ArgumentForm,
    Pattern == SVC<Unspoken, NounComplement<C>>, Saturation == Subjectless
  { self.init(SVC(subject: Unspoken(), complement: NounComplement(noun: complement))) }
}

extension VerbClause where Head == BeVerb {
  /// The phone is on the table. 場所も be の補語のように使えます（SVA）。
  public init<S: NounPhrase, P: PlacePhrase>(subject: S, complement: P)
  where
    S.Form: ArgumentForm,
    Pattern == SVA<S, Place<P>>, Saturation == Complete
  { self.init(SVA(subject: subject, phrase: Place(phrase: complement))) }
  /// the phone that is on the table
  public init<A: Antecedent, P: PlacePhrase>(subject: Gap<A>, complement: P)
  where
    Pattern == SVA<Gap<A>, Place<P>>, Saturation == MissingSubject<A>
  { self.init(SVA(subject: subject, phrase: Place(phrase: complement))) }
  /// to be on the table
  public init<P: PlacePhrase>(complement: P)
  where
    Pattern == SVA<Unspoken, Place<P>>, Saturation == Subjectless
  { self.init(SVA(subject: Unspoken(), phrase: Place(phrase: complement))) }
}

// MARK: - 第3文型 SVO

extension VerbClause where Head: TransitiveVerb {
  /// She likes music.
  public init<S: NounPhrase, O: NounPhrase>(subject: S, object: O)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm,
    Pattern == SVO<S, O>, Saturation == Complete
  { self.init(SVO(subject: subject, object: object)) }
  /// the man who likes music
  public init<A: Antecedent, O: NounPhrase>(subject: Gap<A>, object: O)
  where
    O.Form: ArgumentForm,
    Pattern == SVO<Gap<A>, O>, Saturation == MissingSubject<A>
  { self.init(SVO(subject: subject, object: object)) }
  /// the music that she likes
  public init<S: NounPhrase, A: Antecedent>(subject: S, object: Gap<A>)
  where
    S.Form: ArgumentForm,
    Pattern == SVO<S, Gap<A>>, Saturation == MissingObject<A>
  { self.init(SVO(subject: subject, object: object)) }
  /// to like music / liking music
  public init<O: NounPhrase>(object: O)
  where
    O.Form: ArgumentForm,
    Pattern == SVO<Unspoken, O>, Saturation == Subjectless
  { self.init(SVO(subject: Unspoken(), object: object)) }
  @available(*, unavailable, message: "空いた場所は、1つの節に1つだけです")
  public init<A: Antecedent, B: Antecedent>(subject: Gap<A>, object: Gap<B>)
  where
    Pattern == SVO<Gap<A>, Gap<B>>, Saturation == MissingSubject<A>
  { fatalError() }
}

// MARK: - 第4文型 SVOO

extension VerbClause where Head: DitransitiveVerb {
  /// She gave him a book.
  public init<S: NounPhrase, I: NounPhrase, D: NounPhrase>(subject: S, indirectObject: I, directObject: D)
  where
    S.Form: ArgumentForm, I.Form: ArgumentForm, D.Form: DirectObjectForm,
    Pattern == SVOO<S, I, D>, Saturation == Complete
  { self.init(SVOO(subject: subject, indirectObject: indirectObject, directObject: directObject)) }
  /// the man who gave him a book
  public init<A: Antecedent, I: NounPhrase, D: NounPhrase>(subject: Gap<A>, indirectObject: I, directObject: D)
  where
    I.Form: ArgumentForm, D.Form: DirectObjectForm,
    Pattern == SVOO<Gap<A>, I, D>, Saturation == MissingSubject<A>
  { self.init(SVOO(subject: subject, indirectObject: indirectObject, directObject: directObject)) }
  /// the book that she gave him
  public init<S: NounPhrase, I: NounPhrase, A: Antecedent>(subject: S, indirectObject: I, directObject: Gap<A>)
  where
    S.Form: ArgumentForm, I.Form: ArgumentForm,
    Pattern == SVOO<S, I, Gap<A>>, Saturation == MissingObject<A>
  { self.init(SVOO(subject: subject, indirectObject: indirectObject, directObject: directObject)) }
  /// to give him a book / giving him a book
  public init<I: NounPhrase, D: NounPhrase>(indirectObject: I, directObject: D)
  where
    I.Form: ArgumentForm, D.Form: DirectObjectForm,
    Pattern == SVOO<Unspoken, I, D>, Saturation == Subjectless
  { self.init(SVOO(subject: Unspoken(), indirectObject: indirectObject, directObject: directObject)) }
}

// MARK: - 第4文型を第3文型に書き換えた形

extension VerbClause where Head: GiveTypeVerb {
  /// She gave a book to him.
  public init<S: NounPhrase, O: NounPhrase, R: NounPhrase>(subject: S, object: O, to recipient: R)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm, R.Form: ArgumentForm,
    Pattern == SVOA<S, O, To<R>>, Saturation == Complete
  { self.init(SVOA(subject: subject, object: object, phrase: To(recipient))) }
  /// the man who gave a book to him
  public init<A: Antecedent, O: NounPhrase, R: NounPhrase>(subject: Gap<A>, object: O, to recipient: R)
  where
    O.Form: ArgumentForm, R.Form: ArgumentForm,
    Pattern == SVOA<Gap<A>, O, To<R>>, Saturation == MissingSubject<A>
  { self.init(SVOA(subject: subject, object: object, phrase: To(recipient))) }
  /// the book that she gave to him
  public init<S: NounPhrase, A: Antecedent, R: NounPhrase>(subject: S, object: Gap<A>, to recipient: R)
  where
    S.Form: ArgumentForm, R.Form: ArgumentForm,
    Pattern == SVOA<S, Gap<A>, To<R>>, Saturation == MissingObject<A>
  { self.init(SVOA(subject: subject, object: object, phrase: To(recipient))) }
  /// the man that she gave a book to
  public init<S: NounPhrase, O: NounPhrase, A: Antecedent>(subject: S, object: O, to recipient: Gap<A>)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm,
    Pattern == SVOA<S, O, To<Gap<A>>>, Saturation == MissingObject<A>
  { self.init(SVOA(subject: subject, object: object, phrase: To(gap: recipient))) }
  /// to give a book to him / giving a book to him
  public init<O: NounPhrase, R: NounPhrase>(object: O, to recipient: R)
  where
    O.Form: ArgumentForm, R.Form: ArgumentForm,
    Pattern == SVOA<Unspoken, O, To<R>>, Saturation == Subjectless
  { self.init(SVOA(subject: Unspoken(), object: object, phrase: To(recipient))) }
}

// MARK: - 第5文型 SVOC

extension VerbClause where Head: ComplexTransitiveVerb {
  /// She made him happy.
  public init<S: NounPhrase, O: NounPhrase, C: Adjective>(subject: S, object: O, complement: C)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm,
    Pattern == SVOC<S, O, C>, Saturation == Complete
  { self.init(SVOC(subject: subject, object: object, complement: complement)) }
  /// the woman who made him happy
  public init<A: Antecedent, O: NounPhrase, C: Adjective>(subject: Gap<A>, object: O, complement: C)
  where
    O.Form: ArgumentForm,
    Pattern == SVOC<Gap<A>, O, C>, Saturation == MissingSubject<A>
  { self.init(SVOC(subject: subject, object: object, complement: complement)) }
  /// the man that she made happy
  public init<S: NounPhrase, A: Antecedent, C: Adjective>(subject: S, object: Gap<A>, complement: C)
  where
    S.Form: ArgumentForm,
    Pattern == SVOC<S, Gap<A>, C>, Saturation == MissingObject<A>
  { self.init(SVOC(subject: subject, object: object, complement: complement)) }
  /// to make him happy / making him happy
  public init<O: NounPhrase, C: Adjective>(object: O, complement: C)
  where
    O.Form: ArgumentForm,
    Pattern == SVOC<Unspoken, O, C>, Saturation == Subjectless
  { self.init(SVOC(subject: Unspoken(), object: object, complement: complement)) }
  /// She made him a teacher. 補語が人なら、目的語と数をそろえます。
  public init<S: NounPhrase, O: NounPhrase, C: NounPhrase>(subject: S, object: O, complement: C)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Person, O.Number == C.Number,
    Pattern == SVOC<S, O, NounComplement<C>>, Saturation == Complete
  { self.init(SVOC(subject: subject, object: object, complement: NounComplement(noun: complement))) }
  /// the woman who made him a teacher
  public init<A: Antecedent, O: NounPhrase, C: NounPhrase>(subject: Gap<A>, object: O, complement: C)
  where
    O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Person, O.Number == C.Number,
    Pattern == SVOC<Gap<A>, O, NounComplement<C>>, Saturation == MissingSubject<A>
  { self.init(SVOC(subject: subject, object: object, complement: NounComplement(noun: complement))) }
  /// the man that she made a teacher
  public init<S: NounPhrase, A: Antecedent, C: NounPhrase>(subject: S, object: Gap<A>, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Person, A.Number == C.Number,
    Pattern == SVOC<S, Gap<A>, NounComplement<C>>, Saturation == MissingObject<A>
  { self.init(SVOC(subject: subject, object: object, complement: NounComplement(noun: complement))) }
  /// to make him a teacher
  public init<O: NounPhrase, C: NounPhrase>(object: O, complement: C)
  where
    O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Person, O.Number == C.Number,
    Pattern == SVOC<Unspoken, O, NounComplement<C>>, Saturation == Subjectless
  { self.init(SVOC(subject: Unspoken(), object: object, complement: NounComplement(noun: complement))) }
  /// She made them a team.
  public init<S: NounPhrase, O: NounPhrase, C: NounPhrase>(subject: S, object: O, complement: C)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Thing,
    Pattern == SVOC<S, O, NounComplement<C>>, Saturation == Complete
  { self.init(SVOC(subject: subject, object: object, complement: NounComplement(noun: complement))) }
  /// the woman who made them a team
  public init<A: Antecedent, O: NounPhrase, C: NounPhrase>(subject: Gap<A>, object: O, complement: C)
  where
    O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Thing,
    Pattern == SVOC<Gap<A>, O, NounComplement<C>>, Saturation == MissingSubject<A>
  { self.init(SVOC(subject: subject, object: object, complement: NounComplement(noun: complement))) }
  /// the men that she made a team
  public init<S: NounPhrase, A: Antecedent, C: NounPhrase>(subject: S, object: Gap<A>, complement: C)
  where
    S.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Thing,
    Pattern == SVOC<S, Gap<A>, NounComplement<C>>, Saturation == MissingObject<A>
  { self.init(SVOC(subject: subject, object: object, complement: NounComplement(noun: complement))) }
  /// to make them a team
  public init<O: NounPhrase, C: NounPhrase>(object: O, complement: C)
  where
    O.Form: ArgumentForm, C.Form: ArgumentForm, C.Referent == Thing,
    Pattern == SVOC<Unspoken, O, NounComplement<C>>, Saturation == Subjectless
  { self.init(SVOC(subject: Unspoken(), object: object, complement: NounComplement(noun: complement))) }
}

// MARK: - 第5文型 SVOC で、C が動詞の原形

extension VerbClause where Head: TakesBareInfinitive {
  /// She watched him open the box.
  public init<S: NounPhrase, O: NounPhrase, C: Clause>(subject: S, object: O, complement: C)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm, C.Saturation: PlainForm,
    Pattern == SVOC<S, O, BareInfinitive<C>>, Saturation == Complete
  { self.init(SVOC(subject: subject, object: object, complement: BareInfinitive(content: complement))) }
  /// the woman who watched him open the box
  public init<A: Antecedent, O: NounPhrase, C: Clause>(subject: Gap<A>, object: O, complement: C)
  where
    O.Form: ArgumentForm, C.Saturation: PlainForm,
    Pattern == SVOC<Gap<A>, O, BareInfinitive<C>>, Saturation == MissingSubject<A>
  { self.init(SVOC(subject: subject, object: object, complement: BareInfinitive(content: complement))) }
  /// the man that she watched open the box
  public init<S: NounPhrase, A: Antecedent, C: Clause>(subject: S, object: Gap<A>, complement: C)
  where
    S.Form: ArgumentForm, C.Saturation: PlainForm,
    Pattern == SVOC<S, Gap<A>, BareInfinitive<C>>, Saturation == MissingObject<A>
  { self.init(SVOC(subject: subject, object: object, complement: BareInfinitive(content: complement))) }
  /// to watch him open the box / watching him open the box
  public init<O: NounPhrase, C: Clause>(object: O, complement: C)
  where
    O.Form: ArgumentForm, C.Saturation: PlainForm,
    Pattern == SVOC<Unspoken, O, BareInfinitive<C>>, Saturation == Subjectless
  { self.init(SVOC(subject: Unspoken(), object: object, complement: BareInfinitive(content: complement))) }
}

// MARK: - 決まった前置詞で相手を取る

extension VerbClause where Head: TakesObjectWithTo {
  /// She listens to music.
  public init<S: NounPhrase, O: NounPhrase>(subject: S, to object: O)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm,
    Pattern == SVA<S, To<O>>, Saturation == Complete
  { self.init(SVA(subject: subject, phrase: To(object))) }
  /// the man who listens to music
  public init<A: Antecedent, O: NounPhrase>(subject: Gap<A>, to object: O)
  where
    O.Form: ArgumentForm,
    Pattern == SVA<Gap<A>, To<O>>, Saturation == MissingSubject<A>
  { self.init(SVA(subject: subject, phrase: To(object))) }
  /// the music that she listens to
  public init<S: NounPhrase, A: Antecedent>(subject: S, to object: Gap<A>)
  where
    S.Form: ArgumentForm,
    Pattern == SVA<S, To<Gap<A>>>, Saturation == MissingObject<A>
  { self.init(SVA(subject: subject, phrase: To(gap: object))) }
  /// to listen to music
  public init<O: NounPhrase>(to object: O)
  where
    O.Form: ArgumentForm,
    Pattern == SVA<Unspoken, To<O>>, Saturation == Subjectless
  { self.init(SVA(subject: Unspoken(), phrase: To(object))) }
}

extension VerbClause where Head: TakesObjectWithFor {
  /// She waited for him.
  public init<S: NounPhrase, O: NounPhrase>(subject: S, for object: O)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm,
    Pattern == SVA<S, For<O>>, Saturation == Complete
  { self.init(SVA(subject: subject, phrase: For(object))) }
  /// the man who waited for her
  public init<A: Antecedent, O: NounPhrase>(subject: Gap<A>, for object: O)
  where
    O.Form: ArgumentForm,
    Pattern == SVA<Gap<A>, For<O>>, Saturation == MissingSubject<A>
  { self.init(SVA(subject: subject, phrase: For(object))) }
  /// the man that she waited for
  public init<S: NounPhrase, A: Antecedent>(subject: S, for object: Gap<A>)
  where
    S.Form: ArgumentForm,
    Pattern == SVA<S, For<Gap<A>>>, Saturation == MissingObject<A>
  { self.init(SVA(subject: subject, phrase: For(gap: object))) }
  /// to wait for him
  public init<O: NounPhrase>(for object: O)
  where
    O.Form: ArgumentForm,
    Pattern == SVA<Unspoken, For<O>>, Saturation == Subjectless
  { self.init(SVA(subject: Unspoken(), phrase: For(object))) }
}

extension VerbClause where Head: TakesObjectWithAt {
  /// She looked at him.
  public init<S: NounPhrase, O: NounPhrase>(subject: S, at object: O)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm,
    Pattern == SVA<S, At<O>>, Saturation == Complete
  { self.init(SVA(subject: subject, phrase: At(object))) }
  /// the man who looked at her
  public init<A: Antecedent, O: NounPhrase>(subject: Gap<A>, at object: O)
  where
    O.Form: ArgumentForm,
    Pattern == SVA<Gap<A>, At<O>>, Saturation == MissingSubject<A>
  { self.init(SVA(subject: subject, phrase: At(object))) }
  /// the man that she looked at
  public init<S: NounPhrase, A: Antecedent>(subject: S, at object: Gap<A>)
  where
    S.Form: ArgumentForm,
    Pattern == SVA<S, At<Gap<A>>>, Saturation == MissingObject<A>
  { self.init(SVA(subject: subject, phrase: At(gap: object))) }
  /// to look at him
  public init<O: NounPhrase>(at object: O)
  where
    O.Form: ArgumentForm,
    Pattern == SVA<Unspoken, At<O>>, Saturation == Subjectless
  { self.init(SVA(subject: Unspoken(), phrase: At(object))) }
}

// MARK: - 場所も必要

extension VerbClause where Head: PlacementVerb {
  /// She put the phone on the table.
  public init<S: NounPhrase, O: NounPhrase, P: PlacePhrase>(subject: S, object: O, place: P)
  where
    S.Form: ArgumentForm, O.Form: ArgumentForm,
    Pattern == SVOA<S, O, Place<P>>, Saturation == Complete
  { self.init(SVOA(subject: subject, object: object, phrase: Place(phrase: place))) }
  /// the man who put the phone on the table
  public init<A: Antecedent, O: NounPhrase, P: PlacePhrase>(subject: Gap<A>, object: O, place: P)
  where
    O.Form: ArgumentForm,
    Pattern == SVOA<Gap<A>, O, Place<P>>, Saturation == MissingSubject<A>
  { self.init(SVOA(subject: subject, object: object, phrase: Place(phrase: place))) }
  /// the phone that she put on the table
  public init<S: NounPhrase, A: Antecedent, P: PlacePhrase>(subject: S, object: Gap<A>, place: P)
  where
    S.Form: ArgumentForm,
    Pattern == SVOA<S, Gap<A>, Place<P>>, Saturation == MissingObject<A>
  { self.init(SVOA(subject: subject, object: object, phrase: Place(phrase: place))) }
  /// to put the phone on the table
  public init<O: NounPhrase, P: PlacePhrase>(object: O, place: P)
  where
    O.Form: ArgumentForm,
    Pattern == SVOA<Unspoken, O, Place<P>>, Saturation == Subjectless
  { self.init(SVOA(subject: Unspoken(), object: object, phrase: Place(phrase: place))) }
}
