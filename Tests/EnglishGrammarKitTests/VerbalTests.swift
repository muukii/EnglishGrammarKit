import EnglishGrammarKit
import Testing

@Suite struct VerbalTests {

  @Test func gerunds() {
    let buying = Gerund { Buy { Gift().plural() } }
    // Singular, even with a plural right before the verb.
    #expect(buying { Be { Stressful() } }.render().text == "Buying gifts is stressful.")
    #expect(She { Like { buying } }.render().text == "She likes buying gifts.")
    #expect(She { Talk() }.about { buying }.render().text == "She talks about buying gifts.")
    #expect(
      Gerund {
        Put {
          It()
          On { The { Table() } }
        }.negative()
      }.predicate { Be { Good() } }.render().text
        == "Not putting it on the table is good.")
    #expect(
      Gerund {
        Make {
          He()
          Happy()
        }.manner(Quietly())
      }.predicate { Be { Good() } }.render().text
        == "Quietly making him happy is good.")
    #expect(
      Gerund { Be { A { Teacher() } } }.predicate { Be { Stressful() } }.tense(Past()).render().text
        == "Being a teacher was stressful.")
    #expect(
      Gerund { See { She() }.perfect() }.predicate { Be { Great() } }.render().text
        == "Having seen her is great.")
  }

  @Test func purpose() {
    #expect(
      She { Go() }.place(Home()).tense(Past { Last { Night() } }).purpose { Sleep() }.render().text
        == "She went home last night to sleep.")
    #expect(
      She { Leave() }.purpose { See { He() }.negative() }.tense(Past()).render().text
        == "She left not to see him.")
    #expect(She { Wait() }.purpose { PickUp { He() } }.render().text == "She waits to pick him up.")
  }

  @Test func formalSubject() {
    let sentence = FormalIt {
      Be {
        Great()
        ToInfinitive { Watch { Movie().plural() } }
      }
    }
    #expect(sentence.render().text == "It is great to watch movies.")
    #expect(sentence.question().render().text == "Is it great to watch movies?")
    #expect(sentence.negative(.contracted).tense(Past()).render().text == "It wasn't great to watch movies.")
    #expect(
      FormalIt {
        Seem {
          Good()
          ToInfinitive { Wait { For { He() } } }
        }
      }.render().text == "It seems good to wait for him.")

    // "it" points at what it stands for, wherever it is in the sentence.
    for rendering in [sentence.render(), sentence.question().render()] {
      let it = rendering.tree.first { $0.role == .formalSubject }
      let watch = rendering.tree.first { $0.role == .realSubject }
      #expect(watch?.text == "watch")
      #expect(it?.referentID == watch?.id)
    }
  }

  @Test func bareInfinitives() {
    let open = Open { The { Box() } }
    #expect(
      She {
        Watch {
          He()
          open
        }
      }.tense(Past()).render().text == "She watched him open the box.")
    #expect(
      She {
        Make {
          He()
          open
        }
      }.tense(Past()).render().text == "She made him open the box.")
    #expect(
      I {
        See {
          The { Man() }.that { man in
            She {
              See {
                man
                Go()
              }
            }
          }
        }
      }
      .tense(Past()).render().text == "I saw the man that she saw go.")
    #expect(
      What { thing in
        thing {
          Make {
            She()
            Go()
          }
        }
      }.tense(Past()).render().text == "What made her go?")
  }

  /// The tense of the sentence passes through an infinitive into a relative clause.
  @Test func tenseFlowsThrough() {
    let sentence = FormalIt {
      Be {
        Great()
        ToInfinitive { Use { The { Phone() }.that { phone in He { Buy { phone } } } } }
      }
    }
    #expect(sentence.tense(Past()).render().text == "It was great to use the phone that he bought.")
  }

  /// The order of the modifiers makes no difference to the tense.
  @Test func tenseReachesWhatIsAttachedLater() {
    let phone = The { Phone() }.that { phone in He { Buy { phone } } }
    let left = She { Leave() }
    for text in [
      left.tense(Past()).purpose { Use { phone } }.render().text,
      left.purpose { Use { phone } }.tense(Past()).render().text,
    ] {
      #expect(text == "She left to use the phone that he bought.")
    }
    #expect(
      She { Talk() }.tense(Past(Yesterday())).about { phone }.render().text
        == "She talked about the phone that he bought yesterday.")
  }

  @Test func someone() {
    #expect(Someone { Leave { Their { Phone() } } }.tense(Past()).render().text == "Someone left their phone.")
    #expect(I { See { Someone() } }.render().text == "I see someone.")
    #expect(
      I {
        Give {
          He()
          Something()
        }
      }.render().text == "I give him something.")
    #expect(
      I { See { Someone().that { someone in She { Like { someone } } } } }.render().text
        == "I see someone that she likes.")
  }
}

@Suite struct CompoundSentenceTests {

  private let busy = She { Be { Busy() } }

  @Test func conjunctions() {
    #expect(busy.but { He { Come() }.modal(Can()) }.render().text == "She is busy, but he can come.")
    #expect(busy.so { I { Go() }.place(Home()) }.render().text == "She is busy, so I go home.")
    #expect(
      busy.and { He { Sleep() } }.but { I { Work() } }.render().text
        == "She is busy, and he sleeps, but I work.")
  }

  @Test func eachClauseHasItsOwnTenseAndNegation() {
    #expect(
      busy.tense(Past()).but { He { Be { Busy() } }.negative(.contracted) }.render().text
        == "She was busy, but he isn't busy.")
  }

  @Test func theLastOneCanBeAQuestion() {
    #expect(busy.but { She { Come() }.modal(Can()).question() }.render().text == "She is busy, but can she come?")
  }

  @Test func tokensPointIntoTheText() {
    let rendering = busy.but { She { Go() }.perfect(.contracted) }.render()
    #expect(rendering.text == "She is busy, but she's gone.")
    for token in rendering.tokens {
      let characters = Array(rendering.text)[token.range]
      #expect(String(characters) == token.text)
    }
  }
}
