import EnglishGrammarKit
import Testing

@Suite struct ModalTests {

  @Test func modifierOrder() {
    let go = She { Go() }
    let first = go.negative().perfect().modal(Can()).render()
    let second = go.modal(Can()).perfect().negative().render()
    #expect(first.text == "She cannot have gone.")
    #expect(second.text == first.text)

    let before = Someone().to { someone in Talk().perfect().to { someone } }
    let after = Someone().to { someone in Talk().to { someone }.perfect() }
    #expect(I { Want { before } }.render().text == "I want someone to have talked to.")
    #expect(I { Want { after } }.render().text == "I want someone to have talked to.")
  }

  @Test func theVerbIsPlain() {
    #expect(She { Go() }.modal(Can()).render().text == "She can go.")
    #expect(She { Be { Busy() } }.modal(Should()).render().text == "She should be busy.")
    #expect(She { PickUp { It() } }.modal(Will()).render().text == "She will pick it up.")
  }

  @Test func questions() {
    #expect(She { Go() }.modal(Can()).question().render().text == "Can she go?")
    #expect(She { Be { Busy() } }.modal(Must()).question().render().text == "Must she be busy?")
    #expect(What { thing in She { Buy { thing } }.modal(Should()) }.render().text == "What should she buy?")
    #expect(Who { person in person { Go() }.modal(Can()) }.render().text == "Who can go?")
  }

  @Test func negation() {
    let go = She { Go() }
    #expect(go.modal(Can()).negative().render().text == "She cannot go.")
    #expect(go.modal(Can()).negative().question().render().text == "Can she not go?")
    #expect(go.modal(Can()).negative(.contracted).render().text == "She can't go.")
    #expect(go.modal(Can()).negative(.contracted).question().render().text == "Can't she go?")
    #expect(go.modal(Will()).negative(.contracted).render().text == "She won't go.")
    #expect(go.modal(Should()).negative().render().text == "She should not go.")
    #expect(go.modal(May()).negative(.contracted).render().text == "She may not go.")
  }

  @Test func adverbs() {
    #expect(She { Like { Music() } }.focus(Also()).render().text == "She also likes music.")
    #expect(She { Be { Busy() } }.focus(Also()).render().text == "She is also busy.")
    #expect(She { Go() }.modal(Can()).frequency(Always()).render().text == "She can always go.")
  }

  @Test func modalsStayInTheirClause() {
    let phone = The { Phone() }.that { phone in He { Leave { phone } }.tense(Past()) }
    #expect(She { Use { phone } }.modal(Can()).render().text == "She can use the phone that he left.")

    let own = The { Phone() }.that { phone in He { Use { phone } }.modal(Can()) }
    #expect(She { Buy { own } }.tense(Past()).render().text == "She bought the phone that he can use.")
    let omitted = The { Phone() }.that(.omitted) { phone in He { Use { phone } }.modal(Can()) }
    #expect(She { Buy { omitted } }.tense(Past()).render().text == "She bought the phone he can use.")
  }
}

@Suite struct PerfectTests {

  private let bought = She { Buy { A { Gift() } } }

  @Test func haveAndHas() {
    #expect(bought.perfect().render().text == "She has bought a gift.")
    #expect(They { Go() }.perfect().render().text == "They have gone.")
    #expect(I { Be { Busy() } }.perfect().render().text == "I have been busy.")
    #expect(bought.perfect().tense(Past()).render().text == "She had bought a gift.")
  }

  @Test func contractions() {
    #expect(bought.perfect(.contracted).render().text == "She's bought a gift.")
    #expect(You { Go() }.perfect(.contracted).render().text == "You've gone.")
    #expect(You { Go() }.perfect(.contracted).tense(Past()).render().text == "You'd gone.")
    // Only after a personal pronoun, and never twice.
    #expect(The { Man() }.predicate { Go() }.perfect(.contracted).render().text == "The man has gone.")
    #expect(You { Go() }.perfect(.contracted).question().render().text == "Have you gone?")
    #expect(You { Go() }.perfect(.contracted).negative(.contracted).render().text == "You haven't gone.")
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
    #expect(I { See { It() } }.perfect().render().text == "I have seen it.")
    #expect(I { Eat() }.perfect().render().text == "I have eaten.")
    #expect(I { Write { To { He() } } }.perfect().render().text == "I have written to him.")
    #expect(She { Become { A { Teacher() } } }.perfect().render().text == "She has become a teacher.")
  }
}
