import EnglishGrammarKit
import Testing

@Suite struct ModifierTests {

  @Test func placesAndTime() {
    #expect(She { Go() }.to { School() }.tense(Past()).render().text == "She went to school.")
    #expect(She { Go() }.to { The { School() }.old() }.render().text == "She goes to the old school.")
    #expect(She { Go() }.place(Home()).tense(Past { Last { Night() } }).render().text == "She went home last night.")
    #expect(
      I { Study { English() } }.at { School() }.tense(Present { Every { Day() } }).render().text
        == "I study English at school every day.")
  }

  @Test func timeStaysAtTheEnd() {
    #expect(
      She { Go() }.tense(Past(Yesterday())).to { School() }.with { He() }.render().text
        == "She went to school with him yesterday.")
  }

  @Test func manner() {
    let clause = She { PickUp { The { Phone() } } }.tense(Past())
    #expect(clause.manner(Quickly()).render().text == "She quickly picked up the phone.")
    #expect(clause.manner(Quickly(), at: .end).render().text == "She picked up the phone quickly.")
    #expect(He { Work() }.at { School() }.manner(Hard()).tense(Past()).render().text == "He worked hard at school.")
  }

  @Test func frequency() {
    #expect(She { Go() }.frequency(Always()).render().text == "She always goes.")
    #expect(She { Go() }.frequency(Always()).negative().render().text == "She does not always go.")
    #expect(She { Go() }.frequency(Often()).question().render().text == "Does she often go?")
    #expect(She { Be { Busy() } }.frequency(Usually()).render().text == "She is usually busy.")
    #expect(She { Be { Busy() } }.frequency(Always()).question().render().text == "Is she always busy?")
  }

  /// The same words, attached to different things.
  @Test func attachment() {
    let toVerb = I { See { The { Man() } } }.in { The { Room() } }.tense(Past()).render()
    let toNoun = I { See { The { Man() }.in { The { Room() } } } }.tense(Past()).render()

    #expect(toVerb.text == "I saw the man in the room.")
    #expect(toNoun.text == toVerb.text)

    let word = toVerb.tokens.first { $0.text == "in" }!
    #expect(toVerb.head(of: word)?.text == "saw")
    #expect(toNoun.head(of: word)?.text == "man")
  }

  @Test func complements() {
    #expect(She { Be { A { Teacher() } } }.render().text == "She is a teacher.")
    #expect(The { Phone() }.predicate { Be { On { The { Table() } } } }.render().text == "The phone is on the table.")
  }
}
