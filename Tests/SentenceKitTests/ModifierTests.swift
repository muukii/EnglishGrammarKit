import SentenceKit
import Testing

@Suite struct ModifierTests {

  @Test func placesAndTime() {
    #expect(Go(subject: She()).to(School()).tense(.past).render().text == "She went to school.")
    #expect(Go(subject: She()).to(School().the().old()).render().text == "She goes to the old school.")
    #expect(Go(subject: She()).place(.home).tense(.past(.lastNight)).render().text == "She went home last night.")
    #expect(
      Study(subject: I(), object: English()).at(School()).tense(.present(.everyDay)).render().text
        == "I study English at school every day.")
  }

  @Test func timeStaysAtTheEnd() {
    #expect(
      Go(subject: She()).tense(.past(.yesterday)).to(School()).with(He()).render().text
        == "She went to school with him yesterday.")
  }

  @Test func theInnerTenseBringsItsOwnTime() {
    #expect(Go(subject: She()).tense(.present).tense(.past(.yesterday)).render().text == "She goes.")
  }

  @Test func manner() {
    let clause = PickUp(subject: She(), object: Phone().the()).tense(.past)
    #expect(clause.manner(.quickly).render().text == "She quickly picked up the phone.")
    #expect(clause.manner(.quickly, at: .end).render().text == "She picked up the phone quickly.")
    #expect(Work(subject: He()).at(School()).manner(.hard).tense(.past).render().text == "He worked hard at school.")
  }

  @Test func frequency() {
    #expect(Go(subject: She()).frequency(.always).render().text == "She always goes.")
    #expect(Go(subject: She()).frequency(.always).negative().render().text == "She does not always go.")
    #expect(Go(subject: She()).frequency(.often).question().render().text == "Does she often go?")
    #expect(Be(subject: She(), complement: .busy).frequency(.usually).render().text == "She is usually busy.")
    #expect(Be(subject: She(), complement: .busy).frequency(.always).question().render().text == "Is she always busy?")
  }

  /// The same words, attached to different things.
  @Test func attachment() {
    let toVerb = See(subject: I(), object: Man().the()).in(Room().the()).tense(.past).render()
    let toNoun = See(subject: I(), object: Man().the().in(Room().the())).tense(.past).render()

    #expect(toVerb.text == "I saw the man in the room.")
    #expect(toNoun.text == toVerb.text)

    let word = toVerb.tokens.first { $0.text == "in" }!
    #expect(toVerb.head(of: word)?.text == "saw")
    #expect(toNoun.head(of: word)?.text == "man")
  }

  @Test func complements() {
    #expect(Be(subject: She(), complement: Teacher().a()).render().text == "She is a teacher.")
    #expect(Be(subject: Phone().the(), complement: .on(Table().the())).render().text == "The phone is on the table.")
  }
}
