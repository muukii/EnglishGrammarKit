import EnglishGrammarKit
import Testing

@Suite struct ClausePatternTests {

  @Test func fivePatterns() {
    #expect(Sleep(subject: She()).render().text == "She sleeps.")
    #expect(Look(subject: She(), complement: Happy()).render().text == "She looks happy.")
    #expect(Like(subject: She(), object: Music()).render().text == "She likes music.")
    #expect(
      Give(subject: She(), indirectObject: He(), directObject: Book().a()).tense(Past()).render().text
        == "She gave him a book.")
    #expect(Make(subject: She(), object: He(), complement: Happy()).tense(Past()).render().text == "She made him happy.")
  }

  /// SVOO and SVOC can look the same. Only the structure tells them apart.
  @Test func sameWordsDifferentPatterns() {
    let forHim = Make(subject: She(), indirectObject: He(), directObject: Teacher().a()).tense(Past()).render()
    let intoOne = Make(subject: She(), object: He(), complement: Teacher().a()).tense(Past()).render()

    #expect(forHim.text == "She made him a teacher.")
    #expect(intoOne.text == forHim.text)
    #expect(forHim.tree.children.map(\.role) == [.subject, .indirectObject, .object])
    #expect(intoOne.tree.children.map(\.role) == [.subject, .object, .objectComplement])
  }

  @Test func theOtherWayToGive() {
    #expect(Give(subject: She(), object: It(), to: He()).tense(Past()).render().text == "She gave it to him.")
    #expect(Buy(subject: She(), object: It()).for(He()).tense(Past()).render().text == "She bought it for him.")
  }

  @Test func complementsAgreeWhenBothArePeople() {
    #expect(Be(subject: She(), complement: Teacher().a()).render().text == "She is a teacher.")
    #expect(Be(subject: They(), complement: Teacher().plural()).render().text == "They are teachers.")
    #expect(Be(subject: TheySingular(), complement: Teacher().a()).render().text == "They are a teacher.")
    #expect(Be(subject: You(), complement: Teacher().a()).render().text == "You are a teacher.")
    #expect(Be(subject: YouPlural(), complement: Teacher().plural()).render().text == "You are teachers.")
    #expect(Become(subject: He(), complement: Student().a()).tense(Past()).render().text == "He became a student.")
  }

  @Test func complementsCanDisagreeOtherwise() {
    #expect(Be(subject: They(), complement: Team().a()).render().text == "They are a team.")
    #expect(Be(subject: Problem().the(), complement: Friend().plural().my()).render().text == "The problem is my friends.")
    #expect(Make(subject: She(), object: They(), complement: Team().a()).tense(Past()).render().text == "She made them a team.")
  }

  /// A gap elsewhere in the clause changes nothing about its complement.
  @Test func complementsNextToAGap() {
    #expect(
      See(subject: I(), object: Teacher().the().who { Make(subject: $0, object: They(), complement: Team().a()) })
        .tense(Past()).render().text == "I saw the teacher who made them a team.")
    #expect(
      See(subject: I(), object: Student().plural().the().that { Make(subject: She(), object: $0, complement: Team().a()) })
        .tense(Past()).render().text == "I saw the students that she made a team.")
    #expect(
      See(subject: I(), object: Man().the().that { Make(subject: She(), object: $0, complement: Teacher().a()) })
        .tense(Past()).render().text == "I saw the man that she made a teacher.")
  }

  @Test func predicateOnlyAdjectives() {
    #expect(Be(subject: Child().the(), complement: Asleep()).render().text == "The child is asleep.")
    #expect(Look(subject: She(), complement: Afraid()).render().text == "She looks afraid.")
  }

  @Test func prepositionalVerbs() {
    #expect(Listen(subject: She(), to: Music()).manner(Quietly()).render().text == "She quietly listens to music.")
    #expect(Wait(subject: I(), for: He()).tense(Past(Yesterday())).render().text == "I waited for him yesterday.")
    #expect(Look(subject: He(), at: Phone().the()).render().text == "He looks at the phone.")
    #expect(Reply(subject: She(), to: Email().my()).tense(Past()).render().text == "She replied to my email.")
    #expect(
      Like(subject: I(), object: Music().the().that { Listen(subject: She(), to: $0) }).render().text
        == "I like the music that she listens to.")
  }

  @Test func recipients() {
    #expect(Write(subject: She(), to: He()).tense(Past()).render().text == "She wrote to him.")
    #expect(Write(subject: She(), object: Letter().a(), to: He()).tense(Past()).render().text == "She wrote a letter to him.")
    #expect(Who { Give(subject: She(), object: Book().the(), to: $0) }.tense(Past()).render().text == "Who did she give the book to?")
    #expect(What { Give(subject: She(), object: $0, to: He()) }.tense(Past()).render().text == "What did she give to him?")
  }

  @Test func directions() {
    #expect(Arrive(subject: She()).place(Home()).tense(Past()).render().text == "She arrived home.")
    #expect(Arrive(subject: She()).at(School().the()).tense(Past()).render().text == "She arrived at the school.")
  }

  @Test func places() {
    #expect(Put(subject: She(), object: It(), place: On(Table().the())).tense(Past()).render().text == "She put it on the table.")
    #expect(Be(subject: Phone().the(), complement: On(Table().the())).render().text == "The phone is on the table.")
    #expect(Be(subject: She(), complement: At(School())).render().text == "She is at school.")
  }

  @Test func topics() {
    #expect(Talk(subject: She()).to(He()).about(Movie().the()).tense(Past()).render().text == "She talked to him about the movie.")
    #expect(Discuss(subject: They(), object: Movie().the()).tense(Past()).render().text == "They discussed the movie.")
  }

  @Test func oneVerbInSeveralPatterns() {
    #expect(Read(subject: She()).render().text == "She reads.")
    #expect(Read(subject: She(), object: Book().a()).render().text == "She reads a book.")
    #expect(Read(subject: She(), indirectObject: He(), directObject: Book().a()).render().text == "She reads him a book.")
  }

  @Test func gapsInEveryPattern() {
    #expect(
      Be(subject: Book().the().that { Give(subject: She(), indirectObject: He(), directObject: $0).tense(Past()) }, complement: Old())
        .render().text == "The book that she gave him is old.")
    #expect(
      See(subject: I(), object: Man().the().that { Make(subject: She(), object: $0, complement: Happy()) }).tense(Past()).render().text
        == "I saw the man that she made happy.")
    #expect(
      Be(subject: Phone().the().that(.omitted) { Put(subject: She(), object: $0, place: On(Table().the())).tense(Past()) }, complement: New())
        .render().text == "The phone she put on the table is new.")
    #expect(
      See(subject: I(), object: Man().plural().the().who { Be(subject: $0, complement: Teacher().plural()) }).render().text
        == "I see the men who are teachers.")
  }
}
