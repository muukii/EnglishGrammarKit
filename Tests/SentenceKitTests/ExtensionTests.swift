import SentenceKit
import Testing

// Everything here uses only the public API, the way an app would.

private struct Keyboard: ThingNoun {
  let lexeme = NounLexeme("keyboard")
}

private struct Hour: ThingNoun {
  let lexeme = NounLexeme("hour", sound: .vowel)
}

private enum DrinkVerb: TransitiveVerb {
  static let lexeme = VerbLexeme("drink", past: "drank")
}
private typealias Drink<S: Saturation> = Transitive<DrinkVerb, S>

private struct ForgottenPhone<Owner: Nominal>: Nominal where Owner.Form: ArgumentForm {
  let owner: Owner

  var body: some Nominal<Determined, Nonhuman> {
    Phone().the().old().that { Leave(subject: owner, object: $0).tense(.past) }
  }
}

private struct MorningRoutine<Person: Nominal>: Clause where Person.Form: ArgumentForm {
  let person: Person

  var body: some Clause<Complete> {
    Drink(subject: person, object: Coffee()).frequency(.always).at(School())
  }
}

@Suite struct ExtensionTests {

  @Test func newWords() {
    #expect(Buy(subject: I(), object: Keyboard().a().new()).tense(.past).render().text == "I bought a new keyboard.")
    #expect(Like(subject: I(), object: Hour().this()).render().text == "I like this hour.")
    #expect(Buy(subject: I(), object: Hour().a()).render().text == "I buy an hour.")
    #expect(
      Be(subject: Coffee().the().that { Drink(subject: He(), object: $0) }, complement: .good).render().text
        == "The coffee that he drinks is good.")
  }

  @Test func composition() {
    #expect(
      PickUp(subject: She(), object: ForgottenPhone(owner: He())).tense(.past).render().text
        == "She picked up the old phone that he left.")
    #expect(MorningRoutine(person: She()).render().text == "She always drinks coffee at school.")
    // Modifiers reach into `body`.
    #expect(
      MorningRoutine(person: They()).tense(.past).question().render().text
        == "Did they always drink coffee at school?")
    // Attaching to a composed nominal keeps its determiner.
    #expect(Like(subject: I(), object: ForgottenPhone(owner: He()).black()).render().text
      == "I like the old black phone that he left.")
  }
}
