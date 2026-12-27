import SentenceKit
import Testing

@Suite struct ClausePatternTests {

  @Test func fivePatterns() {
    #expect(Sleep(subject: she).render().text == "She sleeps.")
    #expect(Look(subject: she, complement: .happy).render().text == "She looks happy.")
    #expect(Like(subject: she, object: music).render().text == "She likes music.")
    #expect(
      Give(subject: she, indirectObject: he, directObject: book.a()).tense(.past).render().text
        == "She gave him a book.")
    #expect(Make(subject: she, object: he, complement: .happy).tense(.past).render().text == "She made him happy.")
  }

  /// SVOO and SVOC can look the same. Only the structure tells them apart.
  @Test func sameWordsDifferentPatterns() {
    let forHim = Make(subject: she, indirectObject: he, directObject: teacher.a()).tense(.past).render()
    let intoOne = Make(subject: she, object: he, complement: teacher.a()).tense(.past).render()

    #expect(forHim.text == "She made him a teacher.")
    #expect(intoOne.text == forHim.text)
    #expect(forHim.tree.children.map(\.role) == [.subject, .indirectObject, .object])
    #expect(intoOne.tree.children.map(\.role) == [.subject, .object, .objectComplement])
  }

  @Test func theOtherWayToGive() {
    #expect(Give(subject: she, object: it, to: he).tense(.past).render().text == "She gave it to him.")
    #expect(Buy(subject: she, object: it).for(he).tense(.past).render().text == "She bought it for him.")
  }

  @Test func complementsAgreeWhenBothArePeople() {
    #expect(Be(subject: she, complement: teacher.a()).render().text == "She is a teacher.")
    #expect(Be(subject: they, complement: teacher.plural()).render().text == "They are teachers.")
    #expect(Be(subject: theySingular, complement: teacher.a()).render().text == "They are a teacher.")
    #expect(Be(subject: you, complement: teacher.a()).render().text == "You are a teacher.")
    #expect(Be(subject: youPlural, complement: teacher.plural()).render().text == "You are teachers.")
    #expect(Become(subject: he, complement: student.a()).tense(.past).render().text == "He became a student.")
  }

  @Test func complementsCanDisagreeOtherwise() {
    #expect(Be(subject: they, complement: team.a()).render().text == "They are a team.")
    #expect(Be(subject: problem.the(), complement: friend.plural().my()).render().text == "The problem is my friends.")
    #expect(Make(subject: she, object: they, complement: team.a()).tense(.past).render().text == "She made them a team.")
  }

  /// A gap elsewhere in the clause changes nothing about its complement.
  @Test func complementsNextToAGap() {
    #expect(
      See(subject: I, object: teacher.the().who { Make(subject: $0, object: they, complement: team.a()) })
        .tense(.past).render().text == "I saw the teacher who made them a team.")
    #expect(
      See(subject: I, object: student.plural().the().that { Make(subject: she, object: $0, complement: team.a()) })
        .tense(.past).render().text == "I saw the students that she made a team.")
    #expect(
      See(subject: I, object: man.the().that { Make(subject: she, object: $0, complement: teacher.a()) })
        .tense(.past).render().text == "I saw the man that she made a teacher.")
  }

  @Test func predicateOnlyAdjectives() {
    #expect(Be(subject: child.the(), complement: .asleep).render().text == "The child is asleep.")
    #expect(Look(subject: she, complement: .afraid).render().text == "She looks afraid.")
  }

  @Test func prepositionalVerbs() {
    #expect(Listen(subject: she, to: music).manner(.quietly).render().text == "She quietly listens to music.")
    #expect(Wait(subject: I, for: he).tense(.past(.yesterday)).render().text == "I waited for him yesterday.")
    #expect(Look(subject: he, at: phone.the()).render().text == "He looks at the phone.")
    #expect(Reply(subject: she, to: email.my()).tense(.past).render().text == "She replied to my email.")
    #expect(
      Like(subject: I, object: music.the().that { Listen(subject: she, to: $0) }).render().text
        == "I like the music that she listens to.")
  }

  @Test func recipients() {
    #expect(Write(subject: she, to: he).tense(.past).render().text == "She wrote to him.")
    #expect(Write(subject: she, object: letter.a(), to: he).tense(.past).render().text == "She wrote a letter to him.")
    #expect(Who { Give(subject: she, object: book.the(), to: $0) }.tense(.past).render().text == "Who did she give the book to?")
    #expect(What { Give(subject: she, object: $0, to: he) }.tense(.past).render().text == "What did she give to him?")
  }

  @Test func directions() {
    #expect(Arrive(subject: she).place(.home).tense(.past).render().text == "She arrived home.")
    #expect(Arrive(subject: she).at(school.the()).tense(.past).render().text == "She arrived at the school.")
  }

  @Test func places() {
    #expect(Put(subject: she, object: it, place: .on(table.the())).tense(.past).render().text == "She put it on the table.")
    #expect(Be(subject: phone.the(), complement: .on(table.the())).render().text == "The phone is on the table.")
    #expect(Be(subject: she, complement: .at(school)).render().text == "She is at school.")
  }

  @Test func topics() {
    #expect(Talk(subject: she).to(he).about(movie.the()).tense(.past).render().text == "She talked to him about the movie.")
    #expect(Discuss(subject: they, object: movie.the()).tense(.past).render().text == "They discussed the movie.")
  }

  @Test func oneVerbInSeveralPatterns() {
    #expect(Read(subject: she).render().text == "She reads.")
    #expect(Read(subject: she, object: book.a()).render().text == "She reads a book.")
    #expect(Read(subject: she, indirectObject: he, directObject: book.a()).render().text == "She reads him a book.")
  }

  @Test func gapsInEveryPattern() {
    #expect(
      Be(subject: book.the().that { Give(subject: she, indirectObject: he, directObject: $0).tense(.past) }, complement: .old)
        .render().text == "The book that she gave him is old.")
    #expect(
      See(subject: I, object: man.the().that { Make(subject: she, object: $0, complement: .happy) }).tense(.past).render().text
        == "I saw the man that she made happy.")
    #expect(
      Be(subject: phone.the().that(.omitted) { Put(subject: she, object: $0, place: .on(table.the())).tense(.past) }, complement: .new)
        .render().text == "The phone she put on the table is new.")
    #expect(
      See(subject: I, object: man.plural().the().who { Be(subject: $0, complement: teacher.plural()) }).render().text
        == "I see the men who are teachers.")
  }
}
