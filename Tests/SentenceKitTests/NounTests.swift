import SentenceKit
import Testing

@Suite struct NounTests {

  /// Renders a noun as an object, and returns only the noun.
  private func object(_ phrase: some NounPhrase<some ArgumentForm, some GrammaticalNumber, some ReferentKind>) -> String {
    String(Like(subject: I(), object: phrase).render().text.dropFirst("I like ".count).dropLast())
  }

  @Test func articleFollowsTheNextWord() {
    #expect(object(Phone().a()) == "a phone")
    #expect(object(Phone().a().old()) == "an old phone")
    #expect(object(Phone().old().a()) == "an old phone")
    #expect(object(Apple().a()) == "an apple")
    #expect(object(Apple().a().red()) == "a red apple")
    #expect(object(Umbrella().a()) == "an umbrella")
    #expect(object(University().a()) == "a university")
    #expect(object(University().a().interesting()) == "an interesting university")
  }

  @Test func adjectiveOrder() {
    #expect(object(Dog().a().black().old().beautiful().big()) == "a beautiful big old black dog")
    // The same category keeps the written order.
    #expect(object(Dog().the().interesting().good()) == "the interesting good dog")
  }

  @Test func plurals() {
    #expect(object(Phone().plural()) == "phones")
    #expect(object(City().plural().the()) == "the cities")
    #expect(object(Box().plural().my()) == "my boxes")
    #expect(object(Child().plural().young()) == "young children")
    #expect(object(Woman().plural().these()) == "these women")
    #expect(object(Woman().this()) == "this woman")
    #expect(object(Phone().plural().many()) == "many phones")
    #expect(object(Phone().every().old()) == "every old phone")
  }

  @Test func pluralStaysOnItsNoun() {
    #expect(object(Phone().on(Table().the()).plural()) == "phones on the table")
    #expect(object(Phone().on(Table().the().in(Room().my())).plural().the()) == "the phones on the table in my room")
  }

  @Test func uncountable() {
    #expect(object(Coffee()) == "coffee")
    #expect(object(Coffee().good()) == "good coffee")
    #expect(object(English()) == "English")
    #expect(object(Water().this()) == "this water")
    #expect(object(Water().much()) == "much water")
  }

  @Test func pronounCase() {
    #expect(Like(subject: She(), object: He()).render().text == "She likes him.")
    #expect(Like(subject: They(), object: I()).render().text == "They like me.")
    #expect(Give(subject: I(), object: Book().the(), to: They()).tense(Past()).render().text == "I gave the book to them.")
  }
}
