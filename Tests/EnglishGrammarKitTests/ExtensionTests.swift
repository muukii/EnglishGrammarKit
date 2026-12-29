import EnglishGrammarKit
import Testing

// Everything here uses only the public API, the way an app would.

private struct Keyboard: CountableNoun, RefersToThing { static let forms = CountableForms("keyboard") }
private struct Hour: CountableNoun, RefersToThing { static let forms = CountableForms("hour", sound: .vowel) }
private struct Advice: UncountableNoun { static let spelling = Spelling("advice") }
private struct Emma: ProperNoun, RefersToPerson { static let spelling = Spelling("Emma") }
private struct Heavy: AttributiveAdjective { static let form = AdjectiveForm("heavy", .size) }
private struct Loudly: MannerAdverb { static let text = "loudly" }

private struct DrinkVerb: IntransitiveVerb, TransitiveVerb {
  static let forms = VerbForms("drink", past: "drank", pastParticiple: "drunk")
}
private let Drink = DrinkVerb()

private struct ForgottenPhone<Owner: NounPhrase>: NounPhrase {
  let owner: Owner

  var body: some NounPhrase<Described, Singular, Thing> {
    The { Phone() }.old().that { phone in owner { Leave { phone } }.tense(Past()) }
  }
}

private struct MorningRoutine<Drinker: NounPhrase>: Clause, Sentence {
  let drinker: Drinker

  var body: some PlainClause<DrinkVerb> {
    drinker { Drink { Coffee() } }.frequency(Always()).at { School() }
  }
}

@Suite struct ExtensionTests {

  @Test func newWords() {
    #expect(I { Buy { A { Keyboard() }.new() } }.tense(Past()).render().text == "I bought a new keyboard.")
    #expect(I { Like { The { Keyboard() }.adjective(Heavy()) } }.render().text == "I like the heavy keyboard.")
    #expect(I { Buy { A { Hour() } } }.render().text == "I buy an hour.")
    #expect(Emma { Drink { Coffee() } }.manner(Loudly()).render().text == "Emma loudly drinks coffee.")
    #expect(
      Emma {
        Give {
          Advice()
          To { He() }
        }
      }.render().text == "Emma gives advice to him.")
    #expect(
      The { Coffee() }.that { coffee in He { Drink { coffee } } }.predicate { Be { Good() } }.render().text
        == "The coffee that he drinks is good.")
  }

  @Test func composition() {
    #expect(
      She { PickUp { ForgottenPhone(owner: He()) } }.tense(Past()).render().text
        == "She picked up the old phone that he left.")
    #expect(MorningRoutine(drinker: She()).render().text == "She always drinks coffee at school.")
    // Modifiers reach into `body`.
    #expect(
      MorningRoutine(drinker: They()).tense(Past()).question().render().text
        == "Did they always drink coffee at school?")
    #expect(
      MorningRoutine(drinker: She()).negative().render().text == "She does not always drink coffee at school.")
    #expect(MorningRoutine(drinker: She()).perfect().render().text == "She has always drunk coffee at school.")
    #expect(
      MorningRoutine(drinker: She()).modal(Can()).negative(.contracted).question().render().text
        == "Can't she always drink coffee at school?")
  }
}
