import EnglishGrammarKit
import Testing

private struct Emma: ProperNoun, RefersToPerson { static let spelling = Spelling("Emma") }

@Suite struct VerbTests {

  /// All 29 verbs, in the forms that change their spelling.
  @Test func everyVerb() {
    func forms(_ clause: some PlainClause<some Verb>) -> [String] {
      [
        clause.render().text,
        clause.tense(Past()).render().text,
        clause.negative().render().text,
        clause.tense(Past()).question().render().text,
      ]
    }

    #expect(forms(She { Go() }) == ["She goes.", "She went.", "She does not go.", "Did she go?"])
    #expect(forms(She { Come() }) == ["She comes.", "She came.", "She does not come.", "Did she come?"])
    #expect(forms(She { Sleep() }) == ["She sleeps.", "She slept.", "She does not sleep.", "Did she sleep?"])
    #expect(
      forms(She { Arrive() }) == ["She arrives.", "She arrived.", "She does not arrive.", "Did she arrive?"])
    #expect(forms(She { Work() }) == ["She works.", "She worked.", "She does not work.", "Did she work?"])
    #expect(forms(She { Reply() }) == ["She replies.", "She replied.", "She does not reply.", "Did she reply?"])
    #expect(
      forms(She { PickUp { It() } }) == [
        "She picks it up.", "She picked it up.", "She does not pick it up.", "Did she pick it up?",
      ])
    #expect(
      forms(She { Leave { It() } }) == [
        "She leaves it.", "She left it.", "She does not leave it.", "Did she leave it?",
      ])
    #expect(
      forms(She { See { It() } }) == [
        "She sees it.", "She saw it.", "She does not see it.", "Did she see it?",
      ])
    #expect(
      forms(She { Buy { It() } }) == [
        "She buys it.", "She bought it.", "She does not buy it.", "Did she buy it?",
      ])
    #expect(
      forms(She { Make { It() } }) == [
        "She makes it.", "She made it.", "She does not make it.", "Did she make it?",
      ])
    #expect(
      forms(She { Give { It() } }) == [
        "She gives it.", "She gave it.", "She does not give it.", "Did she give it?",
      ])
    #expect(
      forms(She { Like { It() } }) == [
        "She likes it.", "She liked it.", "She does not like it.", "Did she like it?",
      ])
    #expect(
      forms(She { Use { It() } }) == [
        "She uses it.", "She used it.", "She does not use it.", "Did she use it?",
      ])
    #expect(
      forms(She { Watch { It() } }) == [
        "She watches it.", "She watched it.", "She does not watch it.", "Did she watch it?",
      ])
    #expect(forms(She { Read() }) == ["She reads.", "She read.", "She does not read.", "Did she read?"])
    #expect(forms(She { Write() }) == ["She writes.", "She wrote.", "She does not write.", "Did she write?"])
    #expect(forms(She { Eat() }) == ["She eats.", "She ate.", "She does not eat.", "Did she eat?"])
    #expect(forms(She { Study() }) == ["She studies.", "She studied.", "She does not study.", "Did she study?"])
    #expect(forms(She { Talk() }) == ["She talks.", "She talked.", "She does not talk.", "Did she talk?"])
    #expect(
      forms(She { Listen { To { It() } } }) == [
        "She listens to it.", "She listened to it.", "She does not listen to it.", "Did she listen to it?",
      ])
    #expect(
      forms(She { Wait { For { It() } } }) == [
        "She waits for it.", "She waited for it.", "She does not wait for it.", "Did she wait for it?",
      ])
    #expect(
      forms(She { Look { At { It() } } }) == [
        "She looks at it.", "She looked at it.", "She does not look at it.", "Did she look at it?",
      ])
    #expect(
      forms(She { Discuss { It() } }) == [
        "She discusses it.", "She discussed it.", "She does not discuss it.", "Did she discuss it?",
      ])
    #expect(
      forms(She { Call { It() } }) == [
        "She calls it.", "She called it.", "She does not call it.", "Did she call it?",
      ])
    #expect(
      forms(
        She {
          Put {
            It()
            On { The { Table() } }
          }
        }) == [
          "She puts it on the table.", "She put it on the table.", "She does not put it on the table.",
          "Did she put it on the table?",
        ])
    #expect(
      forms(She { Become { Busy() } }) == [
        "She becomes busy.", "She became busy.", "She does not become busy.", "Did she become busy?",
      ])
    #expect(
      forms(She { Seem { Busy() } }) == [
        "She seems busy.", "She seemed busy.", "She does not seem busy.", "Did she seem busy?",
      ])
    #expect(
      forms(She { Be { Busy() } }) == [
        "She is busy.", "She was busy.", "She is not busy.", "Was she busy?",
      ])
  }

  @Test func agreementWithTheSubject() {
    #expect(I { Go() }.render().text == "I go.")
    #expect(They { Go() }.render().text == "They go.")
    #expect(Emma { Go() }.render().text == "Emma goes.")
    #expect(They { Go() }.negative().render().text == "They do not go.")
    #expect(I { Be { Busy() } }.render().text == "I am busy.")
    #expect(You { Be { Busy() } }.render().text == "You are busy.")
    #expect(We { Be { Busy() } }.tense(Past()).render().text == "We were busy.")
    #expect(These { Phone().plural() }.predicate { Be { Old() } }.render().text == "These phones are old.")
    #expect(The { Water() }.predicate { Be { Good() } }.render().text == "The water is good.")
  }

  @Test func negation() {
    #expect(She { Go() }.negative(.contracted).render().text == "She doesn't go.")
    #expect(They { Go() }.negative(.contracted).tense(Past()).render().text == "They didn't go.")
    #expect(It { Be { Old() } }.negative(.contracted).render().text == "It isn't old.")
    // There is no "amn't".
    #expect(I { Be { Busy() } }.negative(.contracted).render().text == "I am not busy.")
  }

  @Test func questions() {
    #expect(She { Go() }.question().render().text == "Does she go?")
    #expect(She { Go() }.question().negative().tense(Past()).render().text == "Did she not go?")
    #expect(She { Go() }.question().negative(.contracted).tense(Past()).render().text == "Didn't she go?")
    #expect(I { Be { Busy() } }.question().render().text == "Am I busy?")
    #expect(I { Be { Busy() } }.question().negative(.contracted).render().text == "Am I not busy?")
    #expect(
      The { Phone() }.predicate { Be { Old() } }.question().negative(.contracted).render().text
        == "Isn't the phone old?")
  }

  @Test func questionWords() {
    #expect(What { thing in She { PickUp { thing } } }.tense(Past()).render().text == "What did she pick up?")
    #expect(
      Who { person in person { PickUp { The { Phone() } } } }.tense(Past()).render().text == "Who picked up the phone?")
    #expect(Who { person in person { PickUp { It() } } }.negative().render().text == "Who does not pick it up?")
    #expect(Who { person in She { Go() }.with { person } }.tense(Past()).render().text == "Who did she go with?")
    #expect(What { thing in thing { Be { On { The { Table() } } } } }.render().text == "What is on the table?")
    #expect(What { thing in She { Talk() }.about { thing } }.render().text == "What does she talk about?")
    #expect(What { thing in It { Be { thing } } }.render().text == "What is it?")
    #expect(What { thing in They { Listen { To { thing } } } }.render().text == "What do they listen to?")
    #expect(What { thing in They { Read { thing } } }.render().text == "What do they read?")
  }

  @Test func particles() {
    #expect(She { PickUp { The { Phone() } } }.render().text == "She picks up the phone.")
    #expect(She { PickUp { Emma() } }.render().text == "She picks up Emma.")
    #expect(She { PickUp { He() } }.render().text == "She picks him up.")
  }
}
