import EnglishGrammarKit

// 画面で選べるもの。文法のことは書かず、ライブラリのどの型かだけを書きます。
// どの組み合わせが文法に合うかは、Judgment.swift がライブラリの型に尋ねます。

/// 文の中の、部品を選ぶ場所。
public enum Slot: String, CaseIterable, Sendable {
  case subject, verb, frame
  case determiner, adjective, noun, number, description
  case complement
  case adverb, perfect, negative, question, tense, modal

  var title: String {
    switch self {
    case .subject: "主語"
    case .verb: "動詞"
    case .frame: "動詞の中"
    case .determiner: "限定詞"
    case .adjective: "形容詞"
    case .noun: "名詞"
    case .number: "数"
    case .description: "後ろの説明"
    case .complement: "補語"
    case .adverb: "副詞"
    case .perfect: "完了形"
    case .negative: "否定"
    case .question: "疑問文"
    case .tense: "時制"
    case .modal: "助動詞"
    }
  }

  /// 画面に出す順。
  var choices: [any AnyChoice] {
    switch self {
    case .subject: Choices.subjects
    case .verb: Choices.verbs
    case .frame: Choices.frames
    case .determiner: Choices.determiners
    case .adjective: Choices.adjectives
    case .noun: Choices.nouns
    case .number: Choices.numbers
    case .description: Choices.descriptions
    case .complement: Choices.complements
    case .adverb: Choices.adverbs
    case .perfect: Choices.perfects
    case .negative: Choices.negatives
    case .question: Choices.questions
    case .tense: Choices.tenses
    case .modal: Choices.modals
    }
  }
}

protocol AnyChoice: Sendable {
  var id: String { get }
  var label: String { get }
  var note: String { get }
}

struct Choice<Value: Sendable>: AnyChoice {
  /// URLに残す名前。ふつうは、Swiftで書くときの名前です。
  let id: String
  /// 画面に出す名前。
  let label: String
  /// 日本語の短い説明。
  let note: String
  let value: Value

  init(_ id: String, _ note: String, _ value: Value, label: String? = nil) {
    self.id = id
    self.label = label ?? id
    self.note = note
    self.value = value
  }
}

/// 動詞の `{ }` の中に書くものの並び。
enum Frame: String, Sendable {
  case nothing, noun, adjective, to, `for`, at, personNoun, personAdjective, nounPlace, nounPerson, action, personAction, toInfinitive, toGerund, question, whether, personQuestion

  var hasNoun: Bool {
    switch self {
    case .nothing, .adjective, .personAdjective, .action, .personAction, .toInfinitive, .toGerund, .question, .whether, .personQuestion: false
    default: true
    }
  }
  var hasComplement: Bool { self == .adjective || self == .personAdjective }
}

enum Description: String, Sendable { case none, on, that, omitted }
enum Negation: Sendable { case none, full, contracted }
enum TenseChoice: Sendable {
  case unstated
  case present(any TimeExpression)
  case past((any TimeExpression)?)
}

enum Choices {
  static let none = "なし"

  static let subjects: [Choice<any NounPhrase>] = [
    Choice("I", "私", I()), Choice("You", "あなた", You()), Choice("He", "彼", He()), Choice("She", "彼女", She()),
    Choice("It", "それ", It()), Choice("We", "私たち", We()), Choice("They", "彼ら", They()),
    Choice("Someone", "だれか", Someone()),
    Choice(
      "All he has done", "彼がしたことのすべて",
      All().that(.omitted) { all in He { Do { all } }.perfect().tense(.present) }),
    Choice("All he did", "彼がしたことのすべて", All().that(.omitted) { all in He { Do { all } }.tense(.past) }),
    Choice("All he likes", "彼が好きなもののすべて", All().that(.omitted) { all in He { Like { all } }.tense(.present) }),
  ]

  /// 節の付いた主語の、`{ all in` と `}` の間に書くコード。上の値と同じものです。
  static let subjectClauses = [
    "All he has done": "He {\n  Do {\n    all\n  }\n}\n.perfect()\n.tense(.present)",
    "All he did": "He {\n  Do {\n    all\n  }\n}\n.tense(.past)",
    "All he likes": "He {\n  Like {\n    all\n  }\n}\n.tense(.present)",
  ]

  static let verbs: [Choice<any Verb>] = [
    Choice("Sleep", "眠る", Sleep), Choice("Go", "行く", Go), Choice("Arrive", "着く", Arrive),
    Choice("Be", "〜である", Be), Choice("Become", "〜になる", Become), Choice("Look", "〜に見える", Look),
    Choice("Like", "好む", Like), Choice("Buy", "買う", Buy), Choice("PickUp", "拾う", PickUp),
    Choice("Eat", "食べる", Eat), Choice("Leave", "置いていく、去る", Leave), Choice("Discuss", "話し合う", Discuss),
    Choice("Listen", "聞く", Listen), Choice("Wait", "待つ", Wait),
    Choice("Know", "知っている", Know), Choice("Want", "〜したい、ほしい", Want), Choice("Help", "手伝う", Help), Choice("Get", "得る、着く", Get),
    Choice("LookForward", "楽しみにする（to が要る）", LookForward),
    Choice("Wonder", "〜だろうかと思う", Wonder), Choice("Ask", "尋ねる", Ask),
    Choice("Give", "与える", Give), Choice("Make", "作る、〜にする", Make), Choice("Put", "置く", Put),
  ]

  static let frames: [Choice<Frame>] = [
    Choice("nothing", "SV", .nothing, label: "( )"),
    Choice("noun", "SVO か SVC", .noun, label: "{ 名詞 }"),
    Choice("adjective", "SVC", .adjective, label: "{ 形容詞 }"),
    Choice("to", "listen to", .to, label: "{ To { 名詞 } }"),
    Choice("for", "wait for", .for, label: "{ For { 名詞 } }"),
    Choice("at", "look at", .at, label: "{ At { 名詞 } }"),
    Choice("personNoun", "SVOO", .personNoun, label: "{ He() 名詞 }"),
    Choice("personAdjective", "SVOC", .personAdjective, label: "{ He() 形容詞 }"),
    Choice("nounPlace", "put it on", .nounPlace, label: "{ 名詞 On { … } }"),
    Choice("nounPerson", "give it to", .nounPerson, label: "{ 名詞 To { … } }"),
    Choice("action", "原形: be treat, help treat", .action, label: "{ Treat { … } }"),
    Choice("personAction", "人 + 原形: help him carry", .personAction, label: "{ He() Carry { … } }"),
    Choice("toInfinitive", "to 不定詞: get to talk", .toInfinitive, label: "{ ToInfinitive { … } }"),
    Choice("toGerund", "前置詞 to + 動名詞: get to talking", .toGerund, label: "{ To { Gerund { … } } }"),
    Choice("question", "間接疑問文 what", .question, label: "{ What { … } }"),
    Choice("whether", "間接疑問文 whether", .whether, label: "{ ….question() }"),
    Choice("personQuestion", "相手 + 間接疑問文", .personQuestion, label: "{ He() What { … } }"),
  ]

  static let determiners: [Choice<(any Determiner)?>] = [
    Choice(none, "付けない", nil), Choice("A", "1つの", A()), Choice("The", "その", The()), Choice("My", "私の", My()),
    Choice("This", "この", This()), Choice("These", "これらの", These()), Choice("Every", "どの〜も", Every()),
    Choice("Many", "たくさんの（数）", Many()), Choice("Much", "たくさんの（量）", Much()),
  ]

  static let adjectives: [Choice<(any Adjective)?>] = [
    Choice(none, "付けない", nil), Choice("Old", "古い", Old()), Choice("New", "新しい", New()),
    Choice("Big", "大きい", Big()), Choice("Red", "赤い", Red()), Choice("Good", "よい", Good()),
    Choice("Interesting", "おもしろい", Interesting()), Choice("Asleep", "眠っている", Asleep()),
  ]

  static let nouns: [Choice<any NounHeaded>] = [
    Choice("Phone", "電話", Phone()), Choice("Book", "本", Book()), Choice("Apple", "りんご", Apple()),
    Choice("Gift", "贈り物", Gift()), Choice("Teacher", "先生", Teacher()), Choice("Child", "子ども", Child()),
    Choice("Water", "水", Water()), Choice("Music", "音楽", Music()), Choice("It", "それ", It()),
  ]

  static let numbers: [Choice<Bool>] = [Choice("単数", "そのまま", false), Choice("複数", ".plural()", true)]

  static let descriptions: [Choice<Description>] = [
    Choice(none, "付けない", .none), Choice("on the table", "前置詞句", .on),
    Choice("that he left", "関係代名詞の節", .that), Choice("he left", "that を言わない形", .omitted),
  ]

  static let complements: [Choice<any Adjective>] = [
    Choice("Happy", "うれしい", Happy()), Choice("Busy", "忙しい", Busy()), Choice("Tired", "疲れた", Tired()),
    Choice("Great", "すばらしい", Great()), Choice("Old", "古い", Old()), Choice("Asleep", "眠っている", Asleep()),
  ]

  static let adverbs: [Choice<(any Adverb)?>] = [
    Choice(none, "付けない", nil), Choice("Quickly", "すばやく", Quickly()), Choice("Well", "上手に", Well()),
    Choice("Always", "いつも", Always()), Choice("Here", "ここで", Here()), Choice("Home", "家へ", Home()),
  ]

  static let perfects: [Choice<Bool>] = [Choice(none, "付けない", false), Choice("perfect", "have + 過去分詞", true)]
  static let negatives: [Choice<Negation>] = [
    Choice(none, "肯定のまま", .none), Choice("not", "does not", .full), Choice("n't", "doesn't", .contracted),
  ]
  static let questions: [Choice<Bool>] = [Choice(none, "平叙文のまま", false), Choice("question", "Yes / No で聞く", true)]

  // 名前は、前に共有されたURLが開けるように、型の名前のままにしています。コードには label を出します。
  static let tenses: [Choice<TenseChoice>] = [
    Choice(none, "書かないと現在", .unstated),
    Choice("Past()", "過去", .past(nil), label: ".past"),
    Choice("Past(Yesterday())", "過去、昨日", .past(Yesterday()), label: ".past(.yesterday)"),
    Choice("Present(Today())", "現在、今日", .present(Today()), label: ".present(.today)"),
    Choice("Present(Yesterday())", "現在、昨日", .present(Yesterday()), label: ".present(.yesterday)"),
  ]

  static let modals: [Choice<(any Modal)?>] = [
    Choice(none, "付けない", nil), Choice("Can", "〜できる", Can()), Choice("Will", "〜だろう", Will()),
    Choice("Should", "〜すべき", Should()), Choice("May", "〜かもしれない", May()),
  ]
}

/// 選んだものの組。1つの文を決めます。
public struct Selection: Hashable, Sendable {
  private var indices = [Int](repeating: 0, count: Slot.allCases.count)

  public init() {}

  subscript(slot: Slot) -> Int {
    get { indices[Slot.allCases.firstIndex(of: slot)!] }
    set { indices[Slot.allCases.firstIndex(of: slot)!] = newValue }
  }

  /// `subject=She&verb=Buy`。知らない場所や選択肢は読み飛ばします。
  public init(query: String) {
    for pair in query.split(separator: "&") {
      let parts = pair.split(separator: "=", maxSplits: 1)
      guard parts.count == 2, let slot = Slot(rawValue: String(parts[0])),
        let index = slot.choices.firstIndex(where: { $0.id == parts[1] })
      else { continue }
      self[slot] = index
    }
  }

  /// 最初の選択肢のままの場所は書きません。主語だけは書きます。空だと、URLに文がないのと区別できないからです。
  public var query: String {
    Slot.allCases.filter { self[$0] != 0 || $0 == .subject }
      .map { "\($0.rawValue)=\($0.choices[self[$0]].id)" }.joined(separator: "&")
  }

  func with(_ slot: Slot, _ index: Int) -> Selection {
    var copy = self
    copy[slot] = index
    return copy
  }

  var frame: Frame { Choices.frames[self[.frame]].value }

  /// 今の文で意味のある場所。
  public var activeSlots: [Slot] {
    Slot.allCases.filter {
      switch $0 {
      case .determiner, .adjective, .noun, .number, .description: frame.hasNoun
      case .complement: frame.hasComplement
      default: true
      }
    }
  }
}
