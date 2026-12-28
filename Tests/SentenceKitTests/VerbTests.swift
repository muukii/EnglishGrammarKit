import SentenceKit
import Testing

@Suite struct VerbTests {

  /// All 29 verbs, in the forms that change their spelling.
  @Test func everyVerb() {
    func forms(_ clause: some Clause<some Verb, Complete>) -> [String] {
      [
        clause.render().text,
        clause.tense(.past).render().text,
        clause.negative().render().text,
        clause.tense(.past).question().render().text,
      ]
    }

    #expect(forms(Go(subject: she)) == ["She goes.", "She went.", "She does not go.", "Did she go?"])
    #expect(forms(Come(subject: she)) == ["She comes.", "She came.", "She does not come.", "Did she come?"])
    #expect(forms(Sleep(subject: she)) == ["She sleeps.", "She slept.", "She does not sleep.", "Did she sleep?"])
    #expect(
      forms(Arrive(subject: she)) == ["She arrives.", "She arrived.", "She does not arrive.", "Did she arrive?"])
    #expect(forms(Work(subject: she)) == ["She works.", "She worked.", "She does not work.", "Did she work?"])
    #expect(forms(Reply(subject: she)) == ["She replies.", "She replied.", "She does not reply.", "Did she reply?"])
    #expect(
      forms(PickUp(subject: she, object: it)) == [
        "She picks it up.", "She picked it up.", "She does not pick it up.", "Did she pick it up?",
      ])
    #expect(
      forms(Leave(subject: she, object: it)) == [
        "She leaves it.", "She left it.", "She does not leave it.", "Did she leave it?",
      ])
    #expect(
      forms(See(subject: she, object: it)) == [
        "She sees it.", "She saw it.", "She does not see it.", "Did she see it?",
      ])
    #expect(
      forms(Buy(subject: she, object: it)) == [
        "She buys it.", "She bought it.", "She does not buy it.", "Did she buy it?",
      ])
    #expect(
      forms(Make(subject: she, object: it)) == [
        "She makes it.", "She made it.", "She does not make it.", "Did she make it?",
      ])
    #expect(
      forms(Give(subject: she, object: it)) == [
        "She gives it.", "She gave it.", "She does not give it.", "Did she give it?",
      ])
    #expect(
      forms(Like(subject: she, object: it)) == [
        "She likes it.", "She liked it.", "She does not like it.", "Did she like it?",
      ])
    #expect(
      forms(Use(subject: she, object: it)) == [
        "She uses it.", "She used it.", "She does not use it.", "Did she use it?",
      ])
    #expect(
      forms(Watch(subject: she, object: it)) == [
        "She watches it.", "She watched it.", "She does not watch it.", "Did she watch it?",
      ])
    #expect(forms(Read(subject: she)) == ["She reads.", "She read.", "She does not read.", "Did she read?"])
    #expect(forms(Write(subject: she)) == ["She writes.", "She wrote.", "She does not write.", "Did she write?"])
    #expect(forms(Eat(subject: she)) == ["She eats.", "She ate.", "She does not eat.", "Did she eat?"])
    #expect(forms(Study(subject: she)) == ["She studies.", "She studied.", "She does not study.", "Did she study?"])
    #expect(forms(Talk(subject: she)) == ["She talks.", "She talked.", "She does not talk.", "Did she talk?"])
    #expect(
      forms(Listen(subject: she, to: it)) == [
        "She listens to it.", "She listened to it.", "She does not listen to it.", "Did she listen to it?",
      ])
    #expect(
      forms(Wait(subject: she, for: it)) == [
        "She waits for it.", "She waited for it.", "She does not wait for it.", "Did she wait for it?",
      ])
    #expect(
      forms(Look(subject: she, at: it)) == [
        "She looks at it.", "She looked at it.", "She does not look at it.", "Did she look at it?",
      ])
    #expect(
      forms(Discuss(subject: she, object: it)) == [
        "She discusses it.", "She discussed it.", "She does not discuss it.", "Did she discuss it?",
      ])
    #expect(
      forms(Call(subject: she, object: it)) == [
        "She calls it.", "She called it.", "She does not call it.", "Did she call it?",
      ])
    #expect(
      forms(Put(subject: she, object: it, place: .on(table.the()))) == [
        "She puts it on the table.", "She put it on the table.", "She does not put it on the table.",
        "Did she put it on the table?",
      ])
    #expect(
      forms(Become(subject: she, complement: .busy)) == [
        "She becomes busy.", "She became busy.", "She does not become busy.", "Did she become busy?",
      ])
    #expect(
      forms(Seem(subject: she, complement: .busy)) == [
        "She seems busy.", "She seemed busy.", "She does not seem busy.", "Did she seem busy?",
      ])
    #expect(
      forms(Be(subject: she, complement: .busy)) == [
        "She is busy.", "She was busy.", "She is not busy.", "Was she busy?",
      ])
  }

  @Test func agreementWithTheSubject() {
    #expect(Go(subject: I).render().text == "I go.")
    #expect(Go(subject: they).render().text == "They go.")
    #expect(Go(subject: Name("Mu")).render().text == "Mu goes.")
    #expect(Go(subject: they).negative().render().text == "They do not go.")
    #expect(Be(subject: I, complement: .busy).render().text == "I am busy.")
    #expect(Be(subject: you, complement: .busy).render().text == "You are busy.")
    #expect(Be(subject: we, complement: .busy).tense(.past).render().text == "We were busy.")
    #expect(Be(subject: phone.plural().these(), complement: .old).render().text == "These phones are old.")
    #expect(Be(subject: water.the(), complement: .good).render().text == "The water is good.")
  }

  @Test func negation() {
    #expect(Go(subject: she).negative(.contracted).render().text == "She doesn't go.")
    #expect(Go(subject: they).negative(.contracted).tense(.past).render().text == "They didn't go.")
    #expect(Be(subject: it, complement: .old).negative(.contracted).render().text == "It isn't old.")
    // There is no "amn't".
    #expect(Be(subject: I, complement: .busy).negative(.contracted).render().text == "I am not busy.")
  }

  @Test func questions() {
    #expect(Go(subject: she).question().render().text == "Does she go?")
    #expect(Go(subject: she).question().negative().tense(.past).render().text == "Did she not go?")
    #expect(Go(subject: she).question().negative(.contracted).tense(.past).render().text == "Didn't she go?")
    #expect(Be(subject: I, complement: .busy).question().render().text == "Am I busy?")
    #expect(Be(subject: I, complement: .busy).question().negative(.contracted).render().text == "Am I not busy?")
    #expect(
      Be(subject: phone.the(), complement: .old).question().negative(.contracted).render().text
        == "Isn't the phone old?")
  }

  @Test func questionWords() {
    #expect(What { PickUp(subject: she, object: $0) }.tense(.past).render().text == "What did she pick up?")
    #expect(Who { PickUp(subject: $0, object: phone.the()) }.tense(.past).render().text == "Who picked up the phone?")
    #expect(Who { PickUp(subject: $0, object: it) }.negative().render().text == "Who does not pick it up?")
    #expect(Who { Go(subject: she).with($0) }.tense(.past).render().text == "Who did she go with?")
    #expect(What { Be(subject: $0, complement: .on(table.the())) }.render().text == "What is on the table?")
    #expect(What { Talk(subject: she).about($0) }.render().text == "What does she talk about?")
    #expect(What { Be(subject: it, complement: $0) }.render().text == "What is it?")
    #expect(What { Listen(subject: they, to: $0) }.render().text == "What do they listen to?")
    #expect(What { Read(subject: they, object: $0) }.render().text == "What do they read?")
  }

  @Test func particles() {
    #expect(PickUp(subject: she, object: phone.the()).render().text == "She picks up the phone.")
    #expect(PickUp(subject: she, object: Name("Mu")).render().text == "She picks up Mu.")
    #expect(PickUp(subject: she, object: he).render().text == "She picks him up.")
  }
}
