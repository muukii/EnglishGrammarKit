import SentenceKit
import Testing

// Everything here uses only the public API, the way an app would.

private let keyboard = CountableNoun<Thing>("keyboard")
private let hour = CountableNoun<Thing>("hour", sound: .vowel)

extension Adjective where Position == AnyPosition {
  fileprivate static var heavy: Self { Self("heavy", .size) }
}

private enum DrinkVerb: IntransitiveVerb, TransitiveVerb { static let forms = VerbForms("drink", past: "drank") }
private typealias Drink<S: Saturation> = VerbClause<DrinkVerb, S>

private struct ForgottenPhone<Owner: NounPhrase>: NounPhrase where Owner.Form: ArgumentForm {
  let owner: Owner

  var body: some NounPhrase<Determined, Singular, Thing> {
    phone.the().old().that { Leave(subject: owner, object: $0).tense(.past) }
  }
}

private struct MorningRoutine<Drinker: NounPhrase>: Clause where Drinker.Form: ArgumentForm {
  let drinker: Drinker

  var body: some Clause<DrinkVerb, Complete> {
    Drink(subject: drinker, object: coffee).frequency(.always).at(school)
  }
}

@Suite struct ExtensionTests {

  @Test func newWords() {
    #expect(Buy(subject: I, object: keyboard.a().new()).tense(.past).render().text == "I bought a new keyboard.")
    #expect(Like(subject: I, object: keyboard.the().adjective(.heavy)).render().text == "I like the heavy keyboard.")
    #expect(Buy(subject: I, object: hour.a()).render().text == "I buy an hour.")
    #expect(
      Be(subject: coffee.the().that { Drink(subject: he, object: $0) }, complement: .good).render().text
        == "The coffee that he drinks is good.")
  }

  @Test func composition() {
    #expect(
      PickUp(subject: she, object: ForgottenPhone(owner: he)).tense(.past).render().text
        == "She picked up the old phone that he left.")
    #expect(MorningRoutine(drinker: she).render().text == "She always drinks coffee at school.")
    // Modifiers reach into `body`.
    #expect(
      MorningRoutine(drinker: they).tense(.past).question().render().text
        == "Did they always drink coffee at school?")
    // Attaching to a composed noun phrase keeps its determiner.
    #expect(
      Like(subject: I, object: ForgottenPhone(owner: he).black()).render().text
        == "I like the old black phone that he left.")
  }
}
