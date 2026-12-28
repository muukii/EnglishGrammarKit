import EnglishGrammarKit
import Testing

// Everything here uses only the public API, the way an app would.

private struct Keyboard: CountableNoun, RefersToThing { static let forms = CountableForms("keyboard") }
private struct Hour: CountableNoun, RefersToThing { static let forms = CountableForms("hour", sound: .vowel) }
private struct Advice: UncountableNoun { static let spelling = Spelling("advice") }
private struct Emma: ProperNoun, RefersToPerson { static let spelling = Spelling("Emma") }
private struct Heavy: AttributiveAdjective { static let form = AdjectiveForm("heavy", .size) }
private struct Loudly: MannerAdverb { static let text = "loudly" }

private enum DrinkVerb: IntransitiveVerb, TransitiveVerb {
  static let forms = VerbForms("drink", past: "drank", pastParticiple: "drunk")
}
private typealias Drink<P: SentencePattern, S: Saturation> = VerbFrame<DrinkVerb, P, S>

private struct ForgottenPhone<Owner: NounPhrase>: NounPhrase {
  let owner: Owner

  var body: some NounPhrase<Determined, Singular, Thing> {
    Phone().the().old().that { Leave(subject: owner, object: $0).tense(Past()) }
  }
}

private struct MorningRoutine<Drinker: NounPhrase>: Clause, Sentence {
  let drinker: Drinker

  var body: some Clause<DrinkVerb, Complete> {
    Drink(subject: drinker, object: Coffee()).frequency(Always()).at(School())
  }
}

@Suite struct ExtensionTests {

  @Test func newWords() {
    #expect(Buy(subject: I(), object: Keyboard().a().new()).tense(Past()).render().text == "I bought a new keyboard.")
    #expect(Like(subject: I(), object: Keyboard().the().adjective(Heavy())).render().text == "I like the heavy keyboard.")
    #expect(Buy(subject: I(), object: Hour().a()).render().text == "I buy an hour.")
    #expect(Drink(subject: Emma(), object: Coffee()).manner(Loudly()).render().text == "Emma loudly drinks coffee.")
    #expect(Give(subject: Emma(), object: Advice(), to: He()).render().text == "Emma gives advice to him.")
    #expect(
      Be(subject: Coffee().the().that { Drink(subject: He(), object: $0) }, complement: Good()).render().text
        == "The coffee that he drinks is good.")
  }

  @Test func composition() {
    #expect(
      PickUp(subject: She(), object: ForgottenPhone(owner: He())).tense(Past()).render().text
        == "She picked up the old phone that he left.")
    #expect(MorningRoutine(drinker: She()).render().text == "She always drinks coffee at school.")
    // Modifiers reach into `body`.
    #expect(
      MorningRoutine(drinker: They()).tense(Past()).question().render().text
        == "Did they always drink coffee at school?")
    // Attaching to a composed noun phrase keeps its determiner.
    #expect(
      Like(subject: I(), object: ForgottenPhone(owner: He()).black()).render().text
        == "I like the old black phone that he left.")
  }
}
