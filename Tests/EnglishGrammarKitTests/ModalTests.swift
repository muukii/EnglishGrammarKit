import EnglishGrammarKit
import Testing

@Suite struct ModalTests {

  @Test func modifierOrder() {
    let go = Go(subject: She())
    let first = go.negative().perfect().modal(Can()).render()
    let second = go.modal(Can()).perfect().negative().render()
    #expect(first.text == "She cannot have gone.")
    #expect(second.text == first.text)

    let before = Someone().to { Talk().perfect().to($0) }
    let after = Someone().to { Talk().to($0).perfect() }
    #expect(Want(subject: I(), object: before).render().text == "I want someone to have talked to.")
    #expect(Want(subject: I(), object: after).render().text == "I want someone to have talked to.")
  }

  @Test func theVerbIsPlain() {
    #expect(Go(subject: She()).modal(Can()).render().text == "She can go.")
    #expect(Be(subject: She(), complement: Busy()).modal(Should()).render().text == "She should be busy.")
    #expect(PickUp(subject: She(), object: It()).modal(Will()).render().text == "She will pick it up.")
  }

  @Test func questions() {
    #expect(Go(subject: She()).modal(Can()).question().render().text == "Can she go?")
    #expect(Be(subject: She(), complement: Busy()).modal(Must()).question().render().text == "Must she be busy?")
    #expect(What { Buy(subject: She(), object: $0).modal(Should()) }.render().text == "What should she buy?")
    #expect(Who { Go(subject: $0).modal(Can()) }.render().text == "Who can go?")
  }

  @Test func negation() {
    let go = Go(subject: She())
    #expect(go.modal(Can()).negative().render().text == "She cannot go.")
    #expect(go.modal(Can()).negative().question().render().text == "Can she not go?")
    #expect(go.modal(Can()).negative(.contracted).render().text == "She can't go.")
    #expect(go.modal(Can()).negative(.contracted).question().render().text == "Can't she go?")
    #expect(go.modal(Will()).negative(.contracted).render().text == "She won't go.")
    #expect(go.modal(Should()).negative().render().text == "She should not go.")
    #expect(go.modal(May()).negative(.contracted).render().text == "She may not go.")
  }

  @Test func adverbs() {
    #expect(Like(subject: She(), object: Music()).focus(Also()).render().text == "She also likes music.")
    #expect(Be(subject: She(), complement: Busy()).focus(Also()).render().text == "She is also busy.")
    #expect(Go(subject: She()).modal(Can()).frequency(Always()).render().text == "She can always go.")
  }

  @Test func modalsStayInTheirClause() {
    let phone = Phone().the().that { Leave(subject: He(), object: $0).tense(Past()) }
    #expect(Use(subject: She(), object: phone).modal(Can()).render().text == "She can use the phone that he left.")

    let own = Phone().the().that { Use(subject: He(), object: $0).modal(Can()) }
    #expect(Buy(subject: She(), object: own).tense(Past()).render().text == "She bought the phone that he can use.")
    let omitted = Phone().the().that(.omitted) { Use(subject: He(), object: $0).modal(Can()) }
    #expect(Buy(subject: She(), object: omitted).tense(Past()).render().text == "She bought the phone he can use.")
  }
}

@Suite struct PerfectTests {

  private let bought = Buy(subject: She(), object: Gift().a())

  @Test func haveAndHas() {
    #expect(bought.perfect().render().text == "She has bought a gift.")
    #expect(Go(subject: They()).perfect().render().text == "They have gone.")
    #expect(Be(subject: I(), complement: Busy()).perfect().render().text == "I have been busy.")
    #expect(bought.perfect().tense(Past()).render().text == "She had bought a gift.")
  }

  @Test func contractions() {
    #expect(bought.perfect(.contracted).render().text == "She's bought a gift.")
    #expect(Go(subject: You()).perfect(.contracted).render().text == "You've gone.")
    #expect(Go(subject: You()).perfect(.contracted).tense(Past()).render().text == "You'd gone.")
    // Only after a personal pronoun, and never twice.
    #expect(Go(subject: Man().the()).perfect(.contracted).render().text == "The man has gone.")
    #expect(Go(subject: You()).perfect(.contracted).question().render().text == "Have you gone?")
    #expect(Go(subject: You()).perfect(.contracted).negative(.contracted).render().text == "You haven't gone.")
  }

  @Test func negationQuestionsAndModals() {
    #expect(bought.perfect().negative().render().text == "She has not bought a gift.")
    #expect(bought.perfect().negative(.contracted).render().text == "She hasn't bought a gift.")
    #expect(bought.perfect().question().render().text == "Has she bought a gift?")
    #expect(bought.perfect().modal(Should()).render().text == "She should have bought a gift.")
    #expect(bought.modal(Should()).perfect().negative(.contracted).render().text == "She shouldn't have bought a gift.")
    #expect(bought.perfect().frequency(Always()).render().text == "She has always bought a gift.")
  }

  @Test func irregularParticiples() {
    #expect(See(subject: I(), object: It()).perfect().render().text == "I have seen it.")
    #expect(Eat(subject: I()).perfect().render().text == "I have eaten.")
    #expect(Write(subject: I(), to: He()).perfect().render().text == "I have written to him.")
    #expect(Become(subject: She(), complement: Teacher().a()).perfect().render().text == "She has become a teacher.")
  }
}
