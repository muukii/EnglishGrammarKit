// 動詞の一覧。42個あります。
//
// 1行目が、その動詞について知っておくことのすべてです。
//
// - 準拠している protocol: 取れる形
// - forms: 不規則な過去形と過去分詞、句動詞の up など
//
// 2行目は、文を書くときに使う名前です。She { Like { Music() } } のように書きます。
// 間違えやすい形は CommonMistakes.swift にあります。

// MARK: - 自動詞

public struct GoVerb: MotionVerb { public static let forms = VerbForms("go", past: "went", pastParticiple: "gone") }
public let Go = GoVerb()

public struct ComeVerb: MotionVerb { public static let forms = VerbForms("come", past: "came", pastParticiple: "come") }
public let Come = ComeVerb()

public struct RunVerb: MotionVerb { public static let forms = VerbForms("run", past: "ran", pastParticiple: "run", ing: "running") }
public let Run = RunVerb()

public struct SleepVerb: IntransitiveVerb { public static let forms = VerbForms("sleep", past: "slept") }
public let Sleep = SleepVerb()

public struct ArriveVerb: IntransitiveVerb, TakesDirectionAdverb { public static let forms = VerbForms("arrive") }
public let Arrive = ArriveVerb()

public struct WorkVerb: IntransitiveVerb { public static let forms = VerbForms("work") }
public let Work = WorkVerb()

public struct TalkVerb: IntransitiveVerb, TakesTo, TakesAbout { public static let forms = VerbForms("talk") }
public let Talk = TalkVerb()

// MARK: - 自動詞（決まった前置詞で相手を取る）

public struct ListenVerb: IntransitiveVerb, TakesObjectWithTo { public static let forms = VerbForms("listen") }
public let Listen = ListenVerb()

public struct ReplyVerb: IntransitiveVerb, TakesObjectWithTo { public static let forms = VerbForms("reply") }
public let Reply = ReplyVerb()

public struct WaitVerb: IntransitiveVerb, TakesObjectWithFor { public static let forms = VerbForms("wait") }
public let Wait = WaitVerb()

public struct LookForwardVerb: TakesObjectWithTo { public static let forms = VerbForms("look", particle: "forward") }
public let LookForward = LookForwardVerb()

// MARK: - 連結動詞

public struct BeVerb: NominalLinkingVerb, TakesFormalSubject { public static let forms = VerbForms.be }
public let Be = BeVerb()

public struct BecomeVerb: NominalLinkingVerb, TakesFormalSubject { public static let forms = VerbForms("become", past: "became", pastParticiple: "become") }
public let Become = BecomeVerb()

public struct SeemVerb: LinkingVerb, TakesFormalSubject { public static let forms = VerbForms("seem") }
public let Seem = SeemVerb()

public struct LookVerb: LinkingVerb, TakesObjectWithAt { public static let forms = VerbForms("look") }
public let Look = LookVerb()

// MARK: - 他動詞

public struct PickUpVerb: TransitiveVerb { public static let forms = VerbForms("pick", particle: "up") }
public let PickUp = PickUpVerb()

public struct LikeVerb: TakesGerund, TakesToInfinitive { public static let forms = VerbForms("like") }
public let Like = LikeVerb()

public struct EnjoyVerb: TakesGerund { public static let forms = VerbForms("enjoy") }
public let Enjoy = EnjoyVerb()

public struct WantVerb: TakesToInfinitive { public static let forms = VerbForms("want") }
public let Want = WantVerb()

public struct HelpVerb: IntransitiveVerb, TakesBareInfinitiveObject, TakesBareInfinitive { public static let forms = VerbForms("help") }
public let Help = HelpVerb()

/// 過去分詞の gotten は、北アメリカの形です。イギリスでは got です。
public struct GetVerb: TakesToInfinitive, TakesObjectWithTo { public static let forms = VerbForms("get", past: "got", pastParticiple: "gotten", ing: "getting") }
public let Get = GetVerb()

public struct CarryVerb: TransitiveVerb { public static let forms = VerbForms("carry") }
public let Carry = CarryVerb()

public struct UseVerb: TransitiveVerb { public static let forms = VerbForms("use") }
public let Use = UseVerb()

public struct WatchVerb: PerceptionVerb { public static let forms = VerbForms("watch") }
public let Watch = WatchVerb()

public struct DoVerb: TransitiveVerb { public static let forms = VerbForms("do", past: "did", pastParticiple: "done") }
public let Do = DoVerb()

public struct TreatVerb: TransitiveVerb, TakesTo { public static let forms = VerbForms("treat") }
public let Treat = TreatVerb()

public struct DiscussVerb: TakesGerund, TakesQuestion { public static let forms = VerbForms("discuss") }
public let Discuss = DiscussVerb()

// MARK: - 自動詞にも他動詞にもなる動詞

public struct LeaveVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("leave", past: "left") }
public let Leave = LeaveVerb()

public struct SeeVerb: IntransitiveVerb, PerceptionVerb, TakesQuestion { public static let forms = VerbForms("see", past: "saw", pastParticiple: "seen") }
public let See = SeeVerb()

public struct EatVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("eat", past: "ate", pastParticiple: "eaten") }
public let Eat = EatVerb()

public struct OpenVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("open") }
public let Open = OpenVerb()

public struct StudyVerb: IntransitiveVerb, TransitiveVerb { public static let forms = VerbForms("study") }
public let Study = StudyVerb()

// MARK: - 疑問文を取る動詞

public struct KnowVerb: IntransitiveVerb, TransitiveVerb, TakesQuestion, TakesAbout { public static let forms = VerbForms("know", past: "knew", pastParticiple: "known") }
public let Know = KnowVerb()

public struct WonderVerb: IntransitiveVerb, TakesQuestion, TakesAbout { public static let forms = VerbForms("wonder") }
public let Wonder = WonderVerb()

public struct AskVerb: IntransitiveVerb, DitransitiveVerb, TakesQuestion, TakesAbout { public static let forms = VerbForms("ask") }
public let Ask = AskVerb()

// MARK: - 授与動詞

public struct GiveVerb: GiveTypeVerb { public static let forms = VerbForms("give", past: "gave", pastParticiple: "given") }
public let Give = GiveVerb()

public struct ReadVerb: IntransitiveVerb, GiveTypeVerb, TakesObjectWithTo { public static let forms = VerbForms("read", past: "read") }
public let Read = ReadVerb()

public struct WriteVerb: IntransitiveVerb, GiveTypeVerb, TakesObjectWithTo { public static let forms = VerbForms("write", past: "wrote", pastParticiple: "written") }
public let Write = WriteVerb()

public struct BuyVerb: BuyTypeVerb { public static let forms = VerbForms("buy", past: "bought") }
public let Buy = BuyVerb()

public struct MakeVerb: BuyTypeVerb, ComplexTransitiveVerb, CausativeVerb { public static let forms = VerbForms("make", past: "made") }
public let Make = MakeVerb()

// MARK: - 目的語と補語を取る動詞

public struct CallVerb: ComplexTransitiveVerb { public static let forms = VerbForms("call") }
public let Call = CallVerb()

// MARK: - 目的語と場所を取る動詞

public struct PutVerb: PlacementVerb { public static let forms = VerbForms("put", past: "put", ing: "putting") }
public let Put = PutVerb()
