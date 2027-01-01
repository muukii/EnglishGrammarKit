// 日本語から考えると間違えやすい、動詞の使い方。
//
// 「利用できない準拠」として書いてあります。その使い方をすると、message がコンパイルエラーに出ます。
// ここにない組み合わせも、準拠していなければコンパイルできません。説明が型名だけになるのが違いです。

// MARK: - 自動詞なのに、目的語を続けてしまう

@available(*, unavailable, message: "go は自動詞です。行き先は .to { … } か .place(.home) で書きます")
extension GoVerb: TransitiveVerb {}

@available(*, unavailable, message: "sleep は自動詞です。目的語は取れません")
extension SleepVerb: TransitiveVerb {}

@available(*, unavailable, message: "run は「走る」の意味では自動詞です。行き先は .to { … } か .place(.home) で書きます")
extension RunVerb: TransitiveVerb {}

@available(*, unavailable, message: "arrive は自動詞です。着いた場所は .at { … } か .in { … } で書きます")
extension ArriveVerb: TransitiveVerb {}

@available(*, unavailable, message: "talk は自動詞です。話題は .about { … }、相手は .to { … } で書きます")
extension TalkVerb: TransitiveVerb {}

@available(*, unavailable, message: "listen は自動詞です。「〜を聞く」は listen to … で、To { … } に書きます")
extension ListenVerb: TransitiveVerb {}

@available(*, unavailable, message: "reply は自動詞です。「〜に返信する」は reply to … で、To { … } に書きます")
extension ReplyVerb: TransitiveVerb {}

@available(*, unavailable, message: "wait は自動詞です。「〜を待つ」は wait for … で、For { … } に書きます")
extension WaitVerb: TransitiveVerb {}

@available(*, unavailable, message: "look は自動詞です。「〜を見る」は look at … で、At { … } に書きます")
extension LookVerb: TransitiveVerb {}

@available(*, unavailable, message: "「〜を楽しみにする」は look forward to … で、To { … } に書きます")
extension LookForwardVerb: TransitiveVerb {}

@available(*, unavailable, message: "come は自動詞です。来る場所は .to { … } か .place(.home) で書きます")
extension ComeVerb: TransitiveVerb {}

@available(*, unavailable, message: "work は自動詞です。働く場所は .at { … } か .in { … } で書きます")
extension WorkVerb: TransitiveVerb {}

@available(*, unavailable, message: "wonder は自動詞です。後ろに来るのは問いです。物を続けるときは .about { … } と書きます")
extension WonderVerb: TransitiveVerb {}

// MARK: - 前置詞を取り違えてしまう

@available(*, unavailable, message: "「〜を待つ」は wait to ではなく wait for … で、For { … } に書きます")
extension WaitVerb: TakesObjectWithTo {}

// MARK: - 他動詞なのに、目的語を忘れてしまう

@available(*, unavailable, message: "pick up は他動詞です。何を拾うのか、目的語が必要です")
extension PickUpVerb: IntransitiveVerb {}

@available(*, unavailable, message: "like は他動詞です。何が好きなのか、目的語が必要です")
extension LikeVerb: IntransitiveVerb {}

@available(*, unavailable, message: "use は他動詞です。何を使うのか、目的語が必要です")
extension UseVerb: IntransitiveVerb {}

@available(*, unavailable, message: "discuss は他動詞です。何を話し合うのか、目的語が必要です")
extension DiscussVerb: IntransitiveVerb {}

// MARK: - 動名詞と to 不定詞を取り違えてしまう

@available(*, unavailable, message: "enjoy の後ろの動詞は、to 不定詞ではなく動名詞にします: enjoy buying gifts")
extension EnjoyVerb: TakesToInfinitive {}

@available(*, unavailable, message: "want の後ろの動詞は、動名詞ではなく to 不定詞にします: want to buy a gift")
extension WantVerb: TakesGerund {}

@available(*, unavailable, message: "discuss の後ろの動詞は、to 不定詞ではなく動名詞にします: discuss buying gifts")
extension DiscussVerb: TakesToInfinitive {}

@available(*, unavailable, message: "look forward の後ろには、前置詞の to が要ります。To { Gerund { … } } と書きます: look forward to seeing her")
extension LookForwardVerb: TakesGerund {}

@available(*, unavailable, message: "look forward to の to は前置詞です。後ろの動詞は動名詞にして、To { Gerund { … } } と書きます: look forward to seeing her")
extension LookForwardVerb: TakesToInfinitive {}

@available(*, unavailable, message: "enjoy は他動詞です。何を楽しむのか、目的語が必要です")
extension EnjoyVerb: IntransitiveVerb {}

@available(*, unavailable, message: "want は他動詞です。何が欲しいのか、目的語が必要です")
extension WantVerb: IntransitiveVerb {}

// MARK: - 疑問文を取らない動詞に、疑問文を続けてしまう

@available(*, unavailable, message: "like は間接疑問文を取りません。I like what she bought. の what は「買ったもの」という意味の関係代名詞で、まだ書けません")
extension LikeVerb: TakesQuestion {}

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

@available(*, unavailable, message: "受け手は動詞の中に書きます: Give { It(); To { He() } }")
extension GiveVerb: TakesTo {}

@available(*, unavailable, message: "受け手は動詞の中に書きます: Read { It(); To { He() } }")
extension ReadVerb: TakesTo {}

@available(*, unavailable, message: "受け手は動詞の中に書きます: Write { It(); To { He() } }")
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

@available(*, unavailable, message: "yesterday は過去形と一緒に使います: .past(.yesterday)")
extension Yesterday: PresentTime {}

@available(*, unavailable, message: "home は go / come / arrive などと一緒に使います。ほかの動詞では at home とします")
extension Home: PlaceAdverb {}

// MARK: - 副詞の代わりに、形容詞を使ってしまう

@available(*, unavailable, message: "good は形容詞です。動詞を説明するのは副詞の well です")
extension Good: FinalMannerAdverb {
  public static var text: String { "good" }
}

// MARK: - 名詞の前に置けない形容詞

@available(*, unavailable, message: "asleep は名詞の前に置けません。be などの補語にします")
extension Asleep: AttributiveAdjective {}

@available(*, unavailable, message: "awake は名詞の前に置けません。be などの補語にします")
extension Awake: AttributiveAdjective {}

@available(*, unavailable, message: "afraid は名詞の前に置けません。be などの補語にします")
extension Afraid: AttributiveAdjective {}

// MARK: - it is … to に、人の気持ちや状態を入れてしまう

@available(*, unavailable, message: "happy は人の気持ちです。it is ではなく I am happy to … とします")
extension Happy: DescribesAction {}

@available(*, unavailable, message: "busy は人の状態です。it is … to には使えません")
extension Busy: DescribesAction {}

@available(*, unavailable, message: "tired は人の状態です。it is … to には使えません")
extension Tired: DescribesAction {}

@available(*, unavailable, message: "afraid は人の気持ちです。it is ではなく I am afraid to … とします")
extension Afraid: DescribesAction {}

// ドットで書いたとき、.manner に合わない語の説明です。

extension MannerAdverb where Self == Quickly {
  @available(*, unavailable, message: "good は形容詞です。動詞を説明するのは副詞の well です")
  public static var good: Self { Quickly() }

  @available(*, unavailable, message: "always は頻度を表す副詞です。.frequency(.always) と書きます")
  public static var always: Self { Quickly() }

  @available(*, unavailable, message: "usually は頻度を表す副詞です。.frequency(.usually) と書きます")
  public static var usually: Self { Quickly() }

  @available(*, unavailable, message: "often は頻度を表す副詞です。.frequency(.often) と書きます")
  public static var often: Self { Quickly() }

  @available(*, unavailable, message: "also は焦点を当てる副詞です。.focus(.also) と書きます")
  public static var also: Self { Quickly() }

  @available(*, unavailable, message: "here は場所を表す副詞です。.place(.here) と書きます")
  public static var here: Self { Quickly() }

  @available(*, unavailable, message: "there は場所を表す副詞です。.place(.there) と書きます")
  public static var there: Self { Quickly() }

  @available(*, unavailable, message: "home は行き先を表す副詞です。.place(.home) と書きます")
  public static var home: Self { Quickly() }

  @available(*, unavailable, message: "soon は時を表す副詞です。.adverb { Soon() } と書きます")
  public static var soon: Self { Quickly() }
}
