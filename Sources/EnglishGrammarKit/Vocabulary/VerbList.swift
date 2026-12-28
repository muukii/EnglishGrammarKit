// 動詞の一覧。33個あります。
//
// 1行目が、その動詞について知っておくことのすべてです。
//
// - 準拠している protocol: 取れる形
// - forms: 不規則な過去形と過去分詞、句動詞の up など
//
// 2行目は、文を書くときに使う名前です。Like(subject: She(), object: Music()) のように書きます。間違えやすい形は CommonMistakes.swift にあります。

// MARK: - 自動詞

public enum GoVerb: MotionVerb { public static let forms = VerbForms("go", past: "went", pastParticiple: "gone") }
public typealias Go<P: SentencePattern, S: Saturation> = VerbFrame<GoVerb, P, S>

public enum ComeVerb: MotionVerb { public static let forms = VerbForms("come", past: "came", pastParticiple: "come") }
public typealias Come<P: SentencePattern, S: Saturation> = VerbFrame<ComeVerb, P, S>

public enum SleepVerb: IntransitiveVerb { public static let forms = VerbForms("sleep", past: "slept") }
public typealias Sleep<P: SentencePattern, S: Saturation> = VerbFrame<SleepVerb, P, S>

public enum ArriveVerb: IntransitiveVerb, TakesDirectionAdverb { public static let forms = VerbForms("arrive") }
public typealias Arrive<P: SentencePattern, S: Saturation> = VerbFrame<ArriveVerb, P, S>

public enum WorkVerb: IntransitiveVerb { public static let forms = VerbForms("work") }
public typealias Work<P: SentencePattern, S: Saturation> = VerbFrame<WorkVerb, P, S>

public enum TalkVerb: IntransitiveVerb, TakesTo, TakesAbout { public static let forms = VerbForms("talk") }
public typealias Talk<P: SentencePattern, S: Saturation> = VerbFrame<TalkVerb, P, S>

// MARK: - 自動詞（決まった前置詞で相手を取る）

public enum ListenVerb: IntransitiveVerb, TakesObjectWithTo { public static let forms = VerbForms("listen") }
public typealias Listen<P: SentencePattern, S: Saturation> = VerbFrame<ListenVerb, P, S>

public enum ReplyVerb: IntransitiveVerb, TakesObjectWithTo { public static let forms = VerbForms("reply") }
public typealias Reply<P: SentencePattern, S: Saturation> = VerbFrame<ReplyVerb, P, S>

public enum WaitVerb: IntransitiveVerb, TakesObjectWithFor { public static let forms = VerbForms("wait") }
public typealias Wait<P: SentencePattern, S: Saturation> = VerbFrame<WaitVerb, P, S>

// MARK: - 連結動詞

public enum BeVerb: NominalLinkingVerb, TakesFormalSubject { public static let forms = VerbForms.be }
public typealias Be<P: SentencePattern, S: Saturation> = VerbFrame<BeVerb, P, S>

public enum BecomeVerb: NominalLinkingVerb, TakesFormalSubject { public static let forms = VerbForms("become", past: "became", pastParticiple: "become") }
public typealias Become<P: SentencePattern, S: Saturation> = VerbFrame<BecomeVerb, P, S>

public enum SeemVerb: LinkingVerb, TakesFormalSubject { public static let forms = VerbForms("seem") }
public typealias Seem<P: SentencePattern, S: Saturation> = VerbFrame<SeemVerb, P, S>

public enum LookVerb: LinkingVerb, TakesObjectWithAt { public static let forms = VerbForms("look") }
public typealias Look<P: SentencePattern, S: Saturation> = VerbFrame<LookVerb, P, S>

// MARK: - 他動詞

public enum PickUpVerb: TransitiveVerb { public static let forms = VerbForms("pick", particle: "up") }
public typealias PickUp<P: SentencePattern, S: Saturation> = VerbFrame<PickUpVerb, P, S>

public enum LikeVerb: TakesGerund, TakesToInfinitive { public static let forms = VerbForms("like") }
public typealias Like<P: SentencePattern, S: Saturation> = VerbFrame<LikeVerb, P, S>

public enum EnjoyVerb: TakesGerund { public static let forms = VerbForms("enjoy") }
public typealias Enjoy<P: SentencePattern, S: Saturation> = VerbFrame<EnjoyVerb, P, S>

public enum WantVerb: TakesToInfinitive { public static let forms = VerbForms("want") }
public typealias Want<P: SentencePattern, S: Saturation> = VerbFrame<WantVerb, P, S>

public enum HelpVerb: IntransitiveVerb, TakesToInfinitive { public static let forms = VerbForms("help") }
public typealias Help<P: SentencePattern, S: Saturation> = VerbFrame<HelpVerb, P, S>

public enum UseVerb: TransitiveVerb { public static let forms = VerbForms("use") }
public typealias Use<P: SentencePattern, S: Saturation> = VerbFrame<UseVerb, P, S>

public enum WatchVerb: PerceptionVerb { public static let forms = VerbForms("watch") }
public typealias Watch<P: SentencePattern, S: Saturation> = VerbFrame<WatchVerb, P, S>

public enum DiscussVerb: TakesGerund { public static let forms = VerbForms("discuss") }
public typealias Discuss<P: SentencePattern, S: Saturation> = VerbFrame<DiscussVerb, P, S>

// MARK: - 自動詞にも他動詞にもなる動詞

public enum LeaveVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("leave", past: "left") }
public typealias Leave<P: SentencePattern, S: Saturation> = VerbFrame<LeaveVerb, P, S>

public enum SeeVerb: IntransitiveVerb, PerceptionVerb { public static let forms = VerbForms("see", past: "saw", pastParticiple: "seen") }
public typealias See<P: SentencePattern, S: Saturation> = VerbFrame<SeeVerb, P, S>

public enum EatVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("eat", past: "ate", pastParticiple: "eaten") }
public typealias Eat<P: SentencePattern, S: Saturation> = VerbFrame<EatVerb, P, S>

public enum OpenVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("open") }
public typealias Open<P: SentencePattern, S: Saturation> = VerbFrame<OpenVerb, P, S>

public enum StudyVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("study") }
public typealias Study<P: SentencePattern, S: Saturation> = VerbFrame<StudyVerb, P, S>

// MARK: - 授与動詞

public enum GiveVerb: GiveTypeVerb { public static let forms = VerbForms("give", past: "gave", pastParticiple: "given") }
public typealias Give<P: SentencePattern, S: Saturation> = VerbFrame<GiveVerb, P, S>

public enum ReadVerb: IntransitiveVerb, GiveTypeVerb, TakesObjectWithTo { public static let forms = VerbForms("read", past: "read") }
public typealias Read<P: SentencePattern, S: Saturation> = VerbFrame<ReadVerb, P, S>

public enum WriteVerb: IntransitiveVerb, GiveTypeVerb, TakesObjectWithTo { public static let forms = VerbForms("write", past: "wrote", pastParticiple: "written") }
public typealias Write<P: SentencePattern, S: Saturation> = VerbFrame<WriteVerb, P, S>

public enum BuyVerb: BuyTypeVerb { public static let forms = VerbForms("buy", past: "bought") }
public typealias Buy<P: SentencePattern, S: Saturation> = VerbFrame<BuyVerb, P, S>

public enum MakeVerb: BuyTypeVerb, ComplexTransitiveVerb, CausativeVerb { public static let forms = VerbForms("make", past: "made") }
public typealias Make<P: SentencePattern, S: Saturation> = VerbFrame<MakeVerb, P, S>

// MARK: - 目的語と補語を取る動詞

public enum CallVerb: ComplexTransitiveVerb { public static let forms = VerbForms("call") }
public typealias Call<P: SentencePattern, S: Saturation> = VerbFrame<CallVerb, P, S>

// MARK: - 目的語と場所を取る動詞

public enum PutVerb: PlacementVerb { public static let forms = VerbForms("put", past: "put", ing: "putting") }
public typealias Put<P: SentencePattern, S: Saturation> = VerbFrame<PutVerb, P, S>
