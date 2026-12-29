import EnglishGrammarKit
import Testing

@Suite struct VerbalTests {

  @Test func gerunds() {
    let buying = Gerund(Buy(object: Gift().plural()))
    // Singular, even with a plural right before the verb.
    #expect(Be(subject: buying, complement: Stressful()).render().text == "Buying gifts is stressful.")
    #expect(Like(subject: She(), object: buying).render().text == "She likes buying gifts.")
    #expect(Talk(subject: She()).about(buying).render().text == "She talks about buying gifts.")
    #expect(
      Be(subject: Gerund(Put(object: It(), place: On(Table().the())).negative()), complement: Good()).render().text
        == "Not putting it on the table is good.")
    #expect(
      Be(subject: Gerund(Make(object: He(), complement: Happy()).manner(Quietly())), complement: Good()).render().text
        == "Quietly making him happy is good.")
    #expect(
      Be(subject: Gerund(Be(complement: Teacher().a())), complement: Stressful()).tense(Past()).render().text
        == "Being a teacher was stressful.")
    #expect(
      Be(subject: Gerund(See(object: She()).perfect()), complement: Great()).render().text
        == "Having seen her is great.")
  }

  @Test func purpose() {
    #expect(
      Go(subject: She()).place(Home()).tense(Past(Last { Night() })).purpose(Sleep()).render().text
        == "She went home last night to sleep.")
    #expect(
      Leave(subject: She()).purpose(See(object: He()).negative()).tense(Past()).render().text
        == "She left not to see him.")
    #expect(Wait(subject: She()).purpose(PickUp(object: He())).render().text == "She waits to pick him up.")
  }

  @Test func formalSubject() {
    let sentence = Be(subject: FormalIt(), complement: Great(), to: Watch(object: Movie().plural()))
    #expect(sentence.render().text == "It is great to watch movies.")
    #expect(sentence.question().render().text == "Is it great to watch movies?")
    #expect(sentence.negative(.contracted).tense(Past()).render().text == "It wasn't great to watch movies.")
    #expect(Seem(subject: FormalIt(), complement: Good(), to: Wait(for: He())).render().text == "It seems good to wait for him.")

    // "it" points at what it stands for, wherever it is in the sentence.
    for rendering in [sentence.render(), sentence.question().render()] {
      let it = rendering.tree.first { $0.role == .formalSubject }
      let watch = rendering.tree.first { $0.role == .realSubject }
      #expect(watch?.text == "watch")
      #expect(it?.referentID == watch?.id)
    }
  }

  @Test func bareInfinitives() {
    let open = Open(object: Box().the())
    #expect(Watch(subject: She(), object: He(), complement: open).tense(Past()).render().text == "She watched him open the box.")
    #expect(Make(subject: She(), object: He(), complement: open).tense(Past()).render().text == "She made him open the box.")
    #expect(
      See(subject: I(), object: Man().the().that { See(subject: She(), object: $0, complement: Go()) })
        .tense(Past()).render().text == "I saw the man that she saw go.")
    #expect(What { Make(subject: $0, object: She(), complement: Go()) }.tense(Past()).render().text == "What made her go?")
  }

  /// The tense of the sentence passes through an infinitive into a relative clause.
  @Test func tenseFlowsThrough() {
    let sentence = Be(
      subject: FormalIt(), complement: Great(),
      to: Use(object: Phone().the().that { Buy(subject: He(), object: $0) }))
    #expect(sentence.tense(Past()).render().text == "It was great to use the phone that he bought.")
  }

  /// The order of the modifiers makes no difference to the tense.
  @Test func tenseReachesWhatIsAttachedLater() {
    let phone = Phone().the().that { Buy(subject: He(), object: $0) }
    let left = Leave(subject: She())
    for text in [
      left.tense(Past()).purpose(Use(object: phone)).render().text,
      left.purpose(Use(object: phone)).tense(Past()).render().text,
    ] {
      #expect(text == "She left to use the phone that he bought.")
    }
    #expect(
      Talk(subject: She()).tense(Past(Yesterday())).about(phone).render().text
        == "She talked about the phone that he bought yesterday.")
  }

  @Test func someone() {
    #expect(Leave(subject: Someone(), object: Phone().their()).tense(Past()).render().text == "Someone left their phone.")
    #expect(See(subject: I(), object: Someone()).render().text == "I see someone.")
    #expect(Give(subject: I(), indirectObject: He(), directObject: Something()).render().text == "I give him something.")
    #expect(
      See(subject: I(), object: Someone().that { Like(subject: She(), object: $0) }).render().text
        == "I see someone that she likes.")
  }
}

@Suite struct CompoundSentenceTests {

  private let busy = Be(subject: She(), complement: Busy())

  @Test func conjunctions() {
    #expect(busy.but(Come(subject: He()).modal(Can())).render().text == "She is busy, but he can come.")
    #expect(busy.so(Go(subject: I()).place(Home())).render().text == "She is busy, so I go home.")
    #expect(
      busy.and(Sleep(subject: He())).but(Work(subject: I())).render().text
        == "She is busy, and he sleeps, but I work.")
  }

  @Test func eachClauseHasItsOwnTenseAndNegation() {
    #expect(
      busy.tense(Past()).but(Be(subject: He(), complement: Busy()).negative(.contracted)).render().text
        == "She was busy, but he isn't busy.")
  }

  @Test func theLastOneCanBeAQuestion() {
    #expect(busy.but(Come(subject: She()).modal(Can()).question()).render().text == "She is busy, but can she come?")
  }

  @Test func tokensPointIntoTheText() {
    let rendering = busy.but(Go(subject: She()).perfect(.contracted)).render()
    #expect(rendering.text == "She is busy, but she's gone.")
    for token in rendering.tokens {
      let characters = Array(rendering.text)[token.range]
      #expect(String(characters) == token.text)
    }
  }
}
