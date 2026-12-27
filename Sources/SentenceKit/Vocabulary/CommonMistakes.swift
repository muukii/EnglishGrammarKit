// 日本語から考えると間違えやすい、動詞の使い方。
//
// 「利用できない準拠」として書いてあります。その使い方をすると、message がコンパイルエラーに出ます。
// ここにない組み合わせも、準拠していなければコンパイルできません。説明が型名だけになるのが違いです。

// MARK: - 自動詞なのに、目的語を続けてしまう

@available(*, unavailable, message: "go は自動詞です。行き先は .to(…) か .place(.home) で書きます")
extension GoVerb: TransitiveVerb {}

@available(*, unavailable, message: "sleep は自動詞です。目的語は取れません")
extension SleepVerb: TransitiveVerb {}

@available(*, unavailable, message: "arrive は自動詞です。着いた場所は .at(…) か .in(…) で書きます")
extension ArriveVerb: TransitiveVerb {}

@available(*, unavailable, message: "talk は自動詞です。話題は .about(…)、相手は .to(…) で書きます")
extension TalkVerb: TransitiveVerb {}

@available(*, unavailable, message: "listen は自動詞です。「〜を聞く」は listen to … で、to: に書きます")
extension ListenVerb: TransitiveVerb {}

@available(*, unavailable, message: "reply は自動詞です。「〜に返信する」は reply to … で、to: に書きます")
extension ReplyVerb: TransitiveVerb {}

@available(*, unavailable, message: "wait は自動詞です。「〜を待つ」は wait for … で、for: に書きます")
extension WaitVerb: TransitiveVerb {}

@available(*, unavailable, message: "look は自動詞です。「〜を見る」は look at … で、at: に書きます")
extension LookVerb: TransitiveVerb {}

// MARK: - 他動詞なのに、目的語を忘れてしまう

@available(*, unavailable, message: "pick up は他動詞です。何を拾うのか、目的語が必要です")
extension PickUpVerb: IntransitiveVerb {}

@available(*, unavailable, message: "like は他動詞です。何が好きなのか、目的語が必要です")
extension LikeVerb: IntransitiveVerb {}

@available(*, unavailable, message: "use は他動詞です。何を使うのか、目的語が必要です")
extension UseVerb: IntransitiveVerb {}

@available(*, unavailable, message: "discuss は他動詞です。何を話し合うのか、目的語が必要です")
extension DiscussVerb: IntransitiveVerb {}

// MARK: - 場所を忘れてしまう

@available(*, unavailable, message: "put には場所も必要です: put the phone on the table")
extension PutVerb: TransitiveVerb {}

// MARK: - to を付けてしまう

@available(*, unavailable, message: "arrive には to ではなく at か in を使います: arrive at the school")
extension ArriveVerb: TakesTo {}

@available(*, unavailable, message: "leave の行き先は to ではなく for で表します")
extension LeaveVerb: TakesTo {}

@available(*, unavailable, message: "buy の受け手は to ではなく for で表します: buy a book for him")
extension BuyVerb: TakesTo {}

@available(*, unavailable, message: "make の受け手は to ではなく for で表します: make coffee for him")
extension MakeVerb: TakesTo {}

// MARK: - 受け手を modifier で足してしまう

@available(*, unavailable, message: "受け手は引数の to: に書きます: Give(subject: she, object: it, to: he)")
extension GiveVerb: TakesTo {}

@available(*, unavailable, message: "受け手は引数の to: に書きます: Read(subject: she, object: it, to: he)")
extension ReadVerb: TakesTo {}

@available(*, unavailable, message: "受け手は引数の to: に書きます: Write(subject: she, object: it, to: he)")
extension WriteVerb: TakesTo {}

// MARK: - about を付けてしまう

@available(*, unavailable, message: "discuss は他動詞です。about は要りません: discuss the movie")
extension DiscussVerb: TakesAbout {}

// MARK: - 形容詞しか続かないのに、名詞を続けてしまう

@available(*, unavailable, message: "look の後ろに名詞を続けるときは、ふつう look like a teacher とします")
extension LookVerb: NominalLinkingVerb {}

@available(*, unavailable, message: "seem の後ろに名詞を続けるときは、ふつう seem to be a teacher とします")
extension SeemVerb: NominalLinkingVerb {}

// MARK: - 合わない時制・副詞

extension PresentTime {
  @available(*, unavailable, message: "yesterday は過去形と一緒に使います: .past(.yesterday)")
  public static var yesterday: PresentTime { fatalError() }

  @available(*, unavailable, message: "last night は過去形と一緒に使います: .past(.lastNight)")
  public static var lastNight: PresentTime { fatalError() }
}

extension PlaceAdverb {
  // DirectionAdverb にもあるので、移動の動詞ではそちらが選ばれます。
  @available(*, unavailable, message: "home は go / come / arrive などと一緒に使います。ほかの動詞では at home とします")
  public static var home: PlaceAdverb { fatalError() }
}
