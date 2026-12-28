import SentenceKit
import Testing

@Suite struct NounTests {

  /// Renders a noun as an object, and returns only the noun.
  private func object(_ phrase: some NounPhrase<some ArgumentForm, some GrammaticalNumber, some ReferentKind>) -> String {
    String(Like(subject: I, object: phrase).render().text.dropFirst("I like ".count).dropLast())
  }

  @Test func articleFollowsTheNextWord() {
    #expect(object(phone.a()) == "a phone")
    #expect(object(phone.a().old()) == "an old phone")
    #expect(object(phone.old().a()) == "an old phone")
    #expect(object(apple.a()) == "an apple")
    #expect(object(apple.a().red()) == "a red apple")
    #expect(object(umbrella.a()) == "an umbrella")
    #expect(object(university.a()) == "a university")
    #expect(object(university.a().interesting()) == "an interesting university")
  }

  @Test func adjectiveOrder() {
    #expect(object(dog.a().black().old().beautiful().big()) == "a beautiful big old black dog")
    // The same category keeps the written order.
    #expect(object(dog.the().interesting().good()) == "the interesting good dog")
  }

  @Test func plurals() {
    #expect(object(phone.plural()) == "phones")
    #expect(object(city.plural().the()) == "the cities")
    #expect(object(box.plural().my()) == "my boxes")
    #expect(object(child.plural().young()) == "young children")
    #expect(object(woman.plural().these()) == "these women")
    #expect(object(woman.this()) == "this woman")
    #expect(object(phone.plural().many()) == "many phones")
    #expect(object(phone.every().old()) == "every old phone")
  }

  @Test func pluralStaysOnItsNoun() {
    #expect(object(phone.on(table.the()).plural()) == "phones on the table")
    #expect(object(phone.on(table.the().in(room.my())).plural().the()) == "the phones on the table in my room")
  }

  @Test func uncountable() {
    #expect(object(coffee) == "coffee")
    #expect(object(coffee.good()) == "good coffee")
    #expect(object(English) == "English")
    #expect(object(water.this()) == "this water")
    #expect(object(water.much()) == "much water")
  }

  @Test func pronounCase() {
    #expect(Like(subject: she, object: he).render().text == "She likes him.")
    #expect(Like(subject: they, object: I).render().text == "They like me.")
    #expect(Give(subject: I, object: book.the(), to: they).tense(.past).render().text == "I gave the book to them.")
  }
}
