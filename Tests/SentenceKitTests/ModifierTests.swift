import SentenceKit
import Testing

@Suite struct ModifierTests {

  @Test func placesAndTime() {
    #expect(Go(subject: she).to(school).tense(.past).render().text == "She went to school.")
    #expect(Go(subject: she).to(school.the().old()).render().text == "She goes to the old school.")
    #expect(Go(subject: she).place(.home).tense(.past(.lastNight)).render().text == "She went home last night.")
    #expect(
      Study(subject: I, object: English).at(school).tense(.present(.everyDay)).render().text
        == "I study English at school every day.")
  }

  @Test func timeStaysAtTheEnd() {
    #expect(
      Go(subject: she).tense(.past(.yesterday)).to(school).with(he).render().text
        == "She went to school with him yesterday.")
  }

  @Test func theInnerTenseBringsItsOwnTime() {
    #expect(Go(subject: she).tense(.present).tense(.past(.yesterday)).render().text == "She goes.")
  }

  @Test func manner() {
    let clause = PickUp(subject: she, object: phone.the()).tense(.past)
    #expect(clause.manner(.quickly).render().text == "She quickly picked up the phone.")
    #expect(clause.manner(.quickly, at: .end).render().text == "She picked up the phone quickly.")
    #expect(Work(subject: he).at(school).manner(.hard).tense(.past).render().text == "He worked hard at school.")
  }

  @Test func frequency() {
    #expect(Go(subject: she).frequency(.always).render().text == "She always goes.")
    #expect(Go(subject: she).frequency(.always).negative().render().text == "She does not always go.")
    #expect(Go(subject: she).frequency(.often).question().render().text == "Does she often go?")
    #expect(Be(subject: she, complement: .busy).frequency(.usually).render().text == "She is usually busy.")
    #expect(Be(subject: she, complement: .busy).frequency(.always).question().render().text == "Is she always busy?")
  }

  /// The same words, attached to different things.
  @Test func attachment() {
    let toVerb = See(subject: I, object: man.the()).in(room.the()).tense(.past).render()
    let toNoun = See(subject: I, object: man.the().in(room.the())).tense(.past).render()

    #expect(toVerb.text == "I saw the man in the room.")
    #expect(toNoun.text == toVerb.text)

    let word = toVerb.tokens.first { $0.text == "in" }!
    #expect(toVerb.head(of: word)?.text == "saw")
    #expect(toNoun.head(of: word)?.text == "man")
  }

  @Test func complements() {
    #expect(Be(subject: she, complement: teacher.a()).render().text == "She is a teacher.")
    #expect(Be(subject: phone.the(), complement: .on(table.the())).render().text == "The phone is on the table.")
  }
}
