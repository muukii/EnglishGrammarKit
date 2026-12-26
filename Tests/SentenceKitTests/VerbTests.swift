import SentenceKit
import Testing

@Suite struct VerbTests {

  /// All 20 verbs, in the forms that change their spelling.
  @Test func everyVerb() {
    func forms(_ clause: some Clause<Complete>) -> [String] {
      [
        clause.render().text,
        clause.tense(.past).render().text,
        clause.negative().render().text,
        clause.tense(.past).question().render().text,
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
    #expect(
      forms(Be(subject: She(), complement: .busy)) == [
        "She is busy.", "She was busy.", "She is not busy.", "Was she busy?",
      ])
  }

  @Test func agreementWithTheSubject() {
    #expect(Go(subject: I()).render().text == "I go.")
    #expect(Go(subject: They()).render().text == "They go.")
    #expect(Go(subject: Name("Mu")).render().text == "Mu goes.")
    #expect(Go(subject: They()).negative().render().text == "They do not go.")
    #expect(Be(subject: I(), complement: .busy).render().text == "I am busy.")
    #expect(Be(subject: You(), complement: .busy).render().text == "You are busy.")
    #expect(Be(subject: We(), complement: .busy).tense(.past).render().text == "We were busy.")
    #expect(Be(subject: Phone().plural().this(), complement: .old).render().text == "These phones are old.")
    #expect(Be(subject: Water().the(), complement: .good).render().text == "The water is good.")
  }

  @Test func negation() {
    #expect(Go(subject: She()).negative(.contracted).render().text == "She doesn't go.")
    #expect(Go(subject: They()).negative(.contracted).tense(.past).render().text == "They didn't go.")
    #expect(Be(subject: It(), complement: .old).negative(.contracted).render().text == "It isn't old.")
    // There is no "amn't".
    #expect(Be(subject: I(), complement: .busy).negative(.contracted).render().text == "I am not busy.")
  }

  @Test func questions() {
    #expect(Go(subject: She()).question().render().text == "Does she go?")
    #expect(Go(subject: She()).question().negative().tense(.past).render().text == "Did she not go?")
    #expect(Go(subject: She()).question().negative(.contracted).tense(.past).render().text == "Didn't she go?")
    #expect(Be(subject: I(), complement: .busy).question().render().text == "Am I busy?")
    #expect(Be(subject: I(), complement: .busy).question().negative(.contracted).render().text == "Am I not busy?")
    #expect(
      Be(subject: Phone().the(), complement: .old).question().negative(.contracted).render().text
        == "Isn't the phone old?")
  }

  @Test func questionWords() {
    #expect(What { PickUp(subject: She(), object: $0) }.tense(.past).render().text == "What did she pick up?")
    #expect(Who { PickUp(subject: $0, object: Phone().the()) }.tense(.past).render().text == "Who picked up the phone?")
    #expect(Who { PickUp(subject: $0, object: It()) }.negative().render().text == "Who does not pick it up?")
    #expect(Who { Go(subject: She()).with($0) }.tense(.past).render().text == "Who did she go with?")
    #expect(What { Be(subject: $0, complement: .on(Table().the())) }.render().text == "What is on the table?")
    #expect(What { Read(subject: They(), object: $0) }.render().text == "What do they read?")
  }

  @Test func particles() {
    #expect(PickUp(subject: She(), object: Phone().the()).render().text == "She picks up the phone.")
    #expect(PickUp(subject: She(), object: Name("Mu")).render().text == "She picks up Mu.")
    #expect(PickUp(subject: She(), object: He()).render().text == "She picks him up.")
  }
}
