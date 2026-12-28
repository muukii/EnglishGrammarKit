// 動詞の一覧。30個あります。
//
// 1行目が、その動詞について知っておくことのすべてです。
//
// - 準拠している protocol: 取れる形
// - forms: 不規則な過去形と過去分詞、句動詞の up など
//
// 2行目は、文を書くときに使う名前です。間違えやすい形は CommonMistakes.swift にあります。

// MARK: - 自動詞

public enum GoVerb: MotionVerb { public static let forms = VerbForms("go", past: "went", pastParticiple: "gone") }
public typealias Go<S: Saturation> = VerbClause<GoVerb, S>

public enum ComeVerb: MotionVerb { public static let forms = VerbForms("come", past: "came", pastParticiple: "come") }
public typealias Come<S: Saturation> = VerbClause<ComeVerb, S>

public enum SleepVerb: IntransitiveVerb { public static let forms = VerbForms("sleep", past: "slept") }
public typealias Sleep<S: Saturation> = VerbClause<SleepVerb, S>

public enum ArriveVerb: IntransitiveVerb, TakesDirectionAdverb { public static let forms = VerbForms("arrive") }
public typealias Arrive<S: Saturation> = VerbClause<ArriveVerb, S>

public enum WorkVerb: IntransitiveVerb { public static let forms = VerbForms("work") }
public typealias Work<S: Saturation> = VerbClause<WorkVerb, S>

public enum TalkVerb: IntransitiveVerb, TakesTo, TakesAbout { public static let forms = VerbForms("talk") }
public typealias Talk<S: Saturation> = VerbClause<TalkVerb, S>

// MARK: - 自動詞（決まった前置詞で相手を取る）

public enum ListenVerb: IntransitiveVerb, PrepositionalVerb {
  public typealias Preposition = To
  public static let forms = VerbForms("listen")
}
public typealias Listen<S: Saturation> = VerbClause<ListenVerb, S>

public enum ReplyVerb: IntransitiveVerb, PrepositionalVerb {
  public typealias Preposition = To
  public static let forms = VerbForms("reply")
}
public typealias Reply<S: Saturation> = VerbClause<ReplyVerb, S>

public enum WaitVerb: IntransitiveVerb, PrepositionalVerb {
  public typealias Preposition = For
  public static let forms = VerbForms("wait")
}
public typealias Wait<S: Saturation> = VerbClause<WaitVerb, S>

// MARK: - 連結動詞

public enum BeVerb: NominalLinkingVerb, TakesFormalSubject { public static let forms = VerbForms.be }
public typealias Be<S: Saturation> = VerbClause<BeVerb, S>

public enum BecomeVerb: NominalLinkingVerb, TakesFormalSubject { public static let forms = VerbForms("become", past: "became", pastParticiple: "become") }
public typealias Become<S: Saturation> = VerbClause<BecomeVerb, S>

public enum SeemVerb: LinkingVerb, TakesFormalSubject { public static let forms = VerbForms("seem") }
public typealias Seem<S: Saturation> = VerbClause<SeemVerb, S>

public enum LookVerb: LinkingVerb, PrepositionalVerb {
  public typealias Preposition = At
  public static let forms = VerbForms("look")
}
public typealias Look<S: Saturation> = VerbClause<LookVerb, S>

// MARK: - 他動詞

public enum PickUpVerb: TransitiveVerb { public static let forms = VerbForms("pick", particle: "up") }
public typealias PickUp<S: Saturation> = VerbClause<PickUpVerb, S>

public enum LikeVerb: TransitiveVerb { public static let forms = VerbForms("like") }
public typealias Like<S: Saturation> = VerbClause<LikeVerb, S>

public enum UseVerb: TransitiveVerb { public static let forms = VerbForms("use") }
public typealias Use<S: Saturation> = VerbClause<UseVerb, S>

public enum WatchVerb: PerceptionVerb { public static let forms = VerbForms("watch") }
public typealias Watch<S: Saturation> = VerbClause<WatchVerb, S>

public enum DiscussVerb: TransitiveVerb { public static let forms = VerbForms("discuss") }
public typealias Discuss<S: Saturation> = VerbClause<DiscussVerb, S>

// MARK: - 自動詞にも他動詞にもなる動詞

public enum LeaveVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("leave", past: "left") }
public typealias Leave<S: Saturation> = VerbClause<LeaveVerb, S>

public enum SeeVerb: IntransitiveVerb, PerceptionVerb { public static let forms = VerbForms("see", past: "saw", pastParticiple: "seen") }
public typealias See<S: Saturation> = VerbClause<SeeVerb, S>

public enum EatVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("eat", past: "ate", pastParticiple: "eaten") }
public typealias Eat<S: Saturation> = VerbClause<EatVerb, S>

public enum OpenVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("open") }
public typealias Open<S: Saturation> = VerbClause<OpenVerb, S>

public enum StudyVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("study") }
public typealias Study<S: Saturation> = VerbClause<StudyVerb, S>

// MARK: - 授与動詞

public enum GiveVerb: GiveTypeVerb { public static let forms = VerbForms("give", past: "gave", pastParticiple: "given") }
public typealias Give<S: Saturation> = VerbClause<GiveVerb, S>

public enum ReadVerb: IntransitiveVerb, GiveTypeVerb, PrepositionalVerb {
  public typealias Preposition = To
  public static let forms = VerbForms("read", past: "read")
}
public typealias Read<S: Saturation> = VerbClause<ReadVerb, S>

public enum WriteVerb: IntransitiveVerb, GiveTypeVerb, PrepositionalVerb {
  public typealias Preposition = To
  public static let forms = VerbForms("write", past: "wrote", pastParticiple: "written")
}
public typealias Write<S: Saturation> = VerbClause<WriteVerb, S>

public enum BuyVerb: BuyTypeVerb { public static let forms = VerbForms("buy", past: "bought") }
public typealias Buy<S: Saturation> = VerbClause<BuyVerb, S>

public enum MakeVerb: BuyTypeVerb, ComplexTransitiveVerb, CausativeVerb { public static let forms = VerbForms("make", past: "made") }
public typealias Make<S: Saturation> = VerbClause<MakeVerb, S>

// MARK: - 目的語と補語を取る動詞

public enum CallVerb: ComplexTransitiveVerb { public static let forms = VerbForms("call") }
public typealias Call<S: Saturation> = VerbClause<CallVerb, S>

// MARK: - 目的語と場所を取る動詞

public enum PutVerb: PlacementVerb { public static let forms = VerbForms("put", past: "put", ing: "putting") }
public typealias Put<S: Saturation> = VerbClause<PutVerb, S>
