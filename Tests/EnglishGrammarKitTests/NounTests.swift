import EnglishGrammarKit
import Testing

@Suite struct NounTests {

  /// Renders a noun as an object, and returns only the noun.
  private func object(_ phrase: some NounPhrase) -> String {
    String(I { Like { phrase } }.render().text.dropFirst("I like ".count).dropLast())
  }

  @Test func articleFollowsTheNextWord() {
    #expect(object(A { Phone() }) == "a phone")
    #expect(object(A { Phone() }.old()) == "an old phone")
    #expect(object(A { Phone().old() }) == "an old phone")
    #expect(object(A { Apple() }) == "an apple")
    #expect(object(A { Apple() }.red()) == "a red apple")
    #expect(object(A { Umbrella() }) == "an umbrella")
    #expect(object(A { University() }) == "a university")
    #expect(object(A { University() }.interesting()) == "an interesting university")
  }

  @Test func adjectiveOrder() {
    #expect(object(A { Dog() }.black().old().beautiful().big()) == "a beautiful big old black dog")
    // The same category keeps the written order.
    #expect(object(The { Dog() }.interesting().good()) == "the interesting good dog")
  }

  @Test func plurals() {
    #expect(object(Phone().plural()) == "phones")
    #expect(object(The { City().plural() }) == "the cities")
    #expect(object(My { Box().plural() }) == "my boxes")
    #expect(object(Child().plural().young()) == "young children")
    #expect(object(These { Woman().plural() }) == "these women")
    #expect(object(This { Woman() }) == "this woman")
    #expect(object(Many { Phone().plural() }) == "many phones")
    #expect(object(Every { Phone() }.old()) == "every old phone")
  }

  @Test func pluralStaysOnItsNoun() {
    #expect(object(Phone().on { The { Table() } }.plural()) == "phones on the table")
    #expect(
      object(The { Phone().on { The { Table() }.in { My { Room() } } }.plural() })
        == "the phones on the table in my room")
  }

  @Test func uncountable() {
    #expect(object(Coffee()) == "coffee")
    #expect(object(Coffee().good()) == "good coffee")
    #expect(object(English()) == "English")
    #expect(object(This { Water() }) == "this water")
    #expect(object(Much { Water() }) == "much water")
  }

  @Test func pronounCase() {
    #expect(She { Like { He() } }.render().text == "She likes him.")
    #expect(They { Like { I() } }.render().text == "They like me.")
    #expect(
      I {
        Give {
          The { Book() }
          To { They() }
        }
      }.tense(Past()).render().text == "I gave the book to them.")
  }
}
