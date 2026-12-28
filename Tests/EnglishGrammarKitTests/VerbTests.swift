import EnglishGrammarKit
import Testing

private struct Emma: ProperNoun, RefersToPerson { static let spelling = Spelling("Emma") }

@Suite struct VerbTests {

  /// All 29 verbs, in the forms that change their spelling.
  @Test func everyVerb() {
    func forms<C: Clause>(_ clause: C) -> [String] where C.Saturation == Complete, C.Polarity == Affirmative {
      [
        clause.render().text,
        clause.tense(Past()).render().text,
        clause.negative().render().text,
        clause.tense(Past()).question().render().text,
      ]
    }

    #expect(forms(Go(subject: She())) == ["She goes.", "She went.", "She does not go.", "Did she go?"])
    #expect(forms(Come(subject: She())) == ["She comes.", "She came.", "She does not come.", "Did she come?"])
    #expect(forms(Sleep(subject: She())) == ["She sleeps.", "She slept.", "She does not sleep.", "Did she sleep?"])
    #expect(
      forms(Arrive(subject: She())) == ["She arrives.", "She arrived.", "She does not arrive.", "Did she arrive?"])
    #expect(forms(Work(subject: She())) == ["She works.", "She worked.", "She does not work.", "Did she work?"])
    #expect(forms(Reply(subject: She())) == ["She replies.", "She replied.", "She does not reply.", "Did she reply?"])
    #expect(
      forms(PickUp(subject: She(), object: It())) == [
        "She picks it up.", "She picked it up.", "She does not pick it up.", "Did she pick it up?",
      ])
    #expect(
      forms(Leave(subject: She(), object: It())) == [
        "She leaves it.", "She left it.", "She does not leave it.", "Did she leave it?",
      ])
    #expect(
      forms(See(subject: She(), object: It())) == [
        "She sees it.", "She saw it.", "She does not see it.", "Did she see it?",
      ])
    #expect(
      forms(Buy(subject: She(), object: It())) == [
        "She buys it.", "She bought it.", "She does not buy it.", "Did she buy it?",
      ])
    #expect(
      forms(Make(subject: She(), object: It())) == [
        "She makes it.", "She made it.", "She does not make it.", "Did she make it?",
      ])
    #expect(
      forms(Give(subject: She(), object: It())) == [
        "She gives it.", "She gave it.", "She does not give it.", "Did she give it?",
      ])
    #expect(
      forms(Like(subject: She(), object: It())) == [
        "She likes it.", "She liked it.", "She does not like it.", "Did she like it?",
      ])
    #expect(
      forms(Use(subject: She(), object: It())) == [
        "She uses it.", "She used it.", "She does not use it.", "Did she use it?",
      ])
    #expect(
      forms(Watch(subject: She(), object: It())) == [
        "She watches it.", "She watched it.", "She does not watch it.", "Did she watch it?",
      ])
    #expect(forms(Read(subject: She())) == ["She reads.", "She read.", "She does not read.", "Did she read?"])
    #expect(forms(Write(subject: She())) == ["She writes.", "She wrote.", "She does not write.", "Did she write?"])
    #expect(forms(Eat(subject: She())) == ["She eats.", "She ate.", "She does not eat.", "Did she eat?"])
    #expect(forms(Study(subject: She())) == ["She studies.", "She studied.", "She does not study.", "Did she study?"])
    #expect(forms(Talk(subject: She())) == ["She talks.", "She talked.", "She does not talk.", "Did she talk?"])
    #expect(
      forms(Listen(subject: She(), to: It())) == [
        "She listens to it.", "She listened to it.", "She does not listen to it.", "Did she listen to it?",
      ])
    #expect(
      forms(Wait(subject: She(), for: It())) == [
        "She waits for it.", "She waited for it.", "She does not wait for it.", "Did she wait for it?",
      ])
    #expect(
      forms(Look(subject: She(), at: It())) == [
        "She looks at it.", "She looked at it.", "She does not look at it.", "Did she look at it?",
      ])
    #expect(
      forms(Discuss(subject: She(), object: It())) == [
        "She discusses it.", "She discussed it.", "She does not discuss it.", "Did she discuss it?",
      ])
    #expect(
      forms(Call(subject: She(), object: It())) == [
        "She calls it.", "She called it.", "She does not call it.", "Did she call it?",
      ])
    #expect(
      forms(Put(subject: She(), object: It(), place: On(Table().the()))) == [
        "She puts it on the table.", "She put it on the table.", "She does not put it on the table.",
        "Did she put it on the table?",
      ])
    #expect(
      forms(Become(subject: She(), complement: Busy())) == [
        "She becomes busy.", "She became busy.", "She does not become busy.", "Did she become busy?",
      ])
    #expect(
      forms(Seem(subject: She(), complement: Busy())) == [
        "She seems busy.", "She seemed busy.", "She does not seem busy.", "Did she seem busy?",
      ])
    #expect(
      forms(Be(subject: She(), complement: Busy())) == [
        "She is busy.", "She was busy.", "She is not busy.", "Was she busy?",
      ])
  }

  @Test func agreementWithTheSubject() {
    #expect(Go(subject: I()).render().text == "I go.")
    #expect(Go(subject: They()).render().text == "They go.")
    #expect(Go(subject: Emma()).render().text == "Emma goes.")
    #expect(Go(subject: They()).negative().render().text == "They do not go.")
    #expect(Be(subject: I(), complement: Busy()).render().text == "I am busy.")
    #expect(Be(subject: You(), complement: Busy()).render().text == "You are busy.")
    #expect(Be(subject: We(), complement: Busy()).tense(Past()).render().text == "We were busy.")
    #expect(Be(subject: Phone().plural().these(), complement: Old()).render().text == "These phones are old.")
    #expect(Be(subject: Water().the(), complement: Good()).render().text == "The water is good.")
  }

  @Test func negation() {
    #expect(Go(subject: She()).negative(.contracted).render().text == "She doesn't go.")
    #expect(Go(subject: They()).negative(.contracted).tense(Past()).render().text == "They didn't go.")
    #expect(Be(subject: It(), complement: Old()).negative(.contracted).render().text == "It isn't old.")
    // There is no "amn't".
    #expect(Be(subject: I(), complement: Busy()).negative(.contracted).render().text == "I am not busy.")
  }

  @Test func questions() {
    #expect(Go(subject: She()).question().render().text == "Does she go?")
    #expect(Go(subject: She()).question().negative().tense(Past()).render().text == "Did she not go?")
    #expect(Go(subject: She()).question().negative(.contracted).tense(Past()).render().text == "Didn't she go?")
    #expect(Be(subject: I(), complement: Busy()).question().render().text == "Am I busy?")
    #expect(Be(subject: I(), complement: Busy()).question().negative(.contracted).render().text == "Am I not busy?")
    #expect(
      Be(subject: Phone().the(), complement: Old()).question().negative(.contracted).render().text
        == "Isn't the phone old?")
  }

  @Test func questionWords() {
    #expect(What { PickUp(subject: She(), object: $0) }.tense(Past()).render().text == "What did she pick up?")
    #expect(Who { PickUp(subject: $0, object: Phone().the()) }.tense(Past()).render().text == "Who picked up the phone?")
    #expect(Who { PickUp(subject: $0, object: It()) }.negative().render().text == "Who does not pick it up?")
    #expect(Who { Go(subject: She()).with($0) }.tense(Past()).render().text == "Who did she go with?")
    #expect(What { Be(subject: $0, complement: On(Table().the())) }.render().text == "What is on the table?")
    #expect(What { Talk(subject: She()).about($0) }.render().text == "What does she talk about?")
    #expect(What { Be(subject: It(), complement: $0) }.render().text == "What is it?")
    #expect(What { Listen(subject: They(), to: $0) }.render().text == "What do they listen to?")
    #expect(What { Read(subject: They(), object: $0) }.render().text == "What do they read?")
  }

  @Test func particles() {
    #expect(PickUp(subject: She(), object: Phone().the()).render().text == "She picks up the phone.")
    #expect(PickUp(subject: She(), object: Emma()).render().text == "She picks up Emma.")
    #expect(PickUp(subject: She(), object: He()).render().text == "She picks him up.")
  }
}
