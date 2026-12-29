import Testing

@testable import EnglishGrammarKit

private func text(_ sentence: some Sentence) -> String { sentence.render().text }

@Suite struct DegreeTests {
  @Test func degreeWordsOnAdverbs() {
    #expect(text(He { Run() }.adverb { Quickly() }) == "He runs quickly.")
    #expect(text(He { Run() }.adverb { Quickly().degree { Very() } }) == "He runs very quickly.")
    #expect(text(He { Run() }.adverb { Quickly().degree { As() } }) == "He runs as quickly.")
    #expect(
      text(He { Run() }.adverb { Quickly().degree { As { He { Can() } } } }) == "He runs as quickly as he can.")
    #expect(
      text(She { Work() }.adverb { Hard().degree { Very() } }.at { The { School() } })
        == "She works very hard at the school.")
    #expect(
      text(She { Work() }.adverb { Hard().degree { As { She { Could() } } } }.tense(Past()).at { The { School() } })
        == "She worked at the school as hard as she could.")
    #expect(
      text(She { Go() }.adverb { Often().degree { As { She { Can() } } } }.to { School() })
        == "She goes to school as often as she can.")
  }

  @Test func theWholeClauseCanBeSaid() {
    #expect(
      text(He { Run() }.adverb { Quickly().degree { As { She { Run() } } } }.tense(Past()))
        == "He ran as quickly as she ran.")
    #expect(
      text(She { Leave() }.adverb { Soon().degree { As { He { Arrive() } } } }.tense(Past()))
        == "She left as soon as he arrived.")
  }

  @Test func adjectives() {
    #expect(text(He { Be { Tall().degree { Very() } } }) == "He is very tall.")
    #expect(text(He { Be { Tall().degree { As { She { Be() } } } } }) == "He is as tall as she is.")
    #expect(text(He { Be { Tall().degree { As { She { Be() } } } } }.tense(Past())) == "He was as tall as she was.")
    #expect(text(They { Be { Tall().degree { As { I { Be() } } } } }) == "They are as tall as I am.")
    #expect(text(He { Be { Tall().degree { As { She { Be() } } } } }.negative()) == "He is not as tall as she is.")
    #expect(
      text(
        She {
          Make {
            He()
            Happy().degree { Very() }
          }
        }.tense(Past())) == "She made him very happy.")
    #expect(
      text(
        FormalIt {
          Be {
            Good().degree { Very() }
            ToInfinitive { See { She() } }
          }
        }) == "It is very good to see her.")
    #expect(
      text(She { Buy { A { Phone().adjective { Old().degree { Very() } } } } }.tense(Past()))
        == "She bought a very old phone.")
  }

  @Test func asSoonAsPossible() {
    let full = She { Reply() }
      .adverb {
        Soon().degree {
          As {
            FormalIt {
              Be {
                Possible()
                OmittedToInfinitive()
              }
            }
          }
        }
      }
      .modal(Should())
    #expect(text(full) == "She should reply as soon as it is possible.")

    let reduced = She { Reply() }
      .adverb {
        Soon().degree {
          As {
            FormalIt {
              Be {
                Possible()
                OmittedToInfinitive()
              }
            }.subjectAndBe(.omitted)
          }
        }
      }
      .modal(Should())
    #expect(text(reduced) == "She should reply as soon as possible.")

    let short = She { Reply() }
      .adverb { Soon().degree { As { Possible() } } }
      .modal(Should())
    #expect(text(short) == "She should reply as soon as possible.")
    #expect(type(of: short) == type(of: reduced))

    #expect(
      text(
        She { Reply() }.adverb {
          Soon().degree {
            As {
              FormalIt {
                Be {
                  Possible()
                  ToInfinitive { Reply() }
                }
              }
            }
          }
        })
        == "She replies as soon as it is possible to reply.")
    #expect(
      text(She { Reply() }.adverb { Soon().degree { As { She { Can() } } } }.modal(Will()))
        == "She will reply as soon as she can.")
    #expect(
      text(She { Reply() }.adverb { Quickly().degree { As { Possible() } } }.modal(Should()).question())
        == "Should she reply as quickly as possible?")
    #expect(
      text(He { Run() }.adverb { Slowly().degree { As { Necessary() } } }) == "He runs as slowly as necessary.")
  }

  @Test func whatIsLeftOutStaysInTheTree() {
    #expect(
      She { Reply() }.adverb { Soon().degree { As { Possible() } } }.render().tree.treeDescription == """
        replies  … 文の中心
        ├─ She  … replies の主語
        └─ soon  … いつ replies か
           └─ as  … どのくらい soon か
              └─ (is)  … as が、何と同じくらいかを言う節
                 ├─ as  … 比べる節をつなぐ
                 ├─ (it)  … (is) の形式主語（本当の主語の代わり）（＝(replies)）
                 ├─ possible  … (is) の補語（主語を説明する）
                 └─ (replies)  … (is) の本当の主語（＝replies）
        """)
    #expect(
      He { Be { Tall().degree { As { She { Be() } } } } }.render().tree.treeDescription == """
        is  … 文の中心
        ├─ He  … is の主語
        └─ tall  … is の補語（主語を説明する）
           └─ as  … どのくらい tall か
              └─ is  … as が、何と同じくらいかを言う節
                 ├─ as  … 比べる節をつなぐ
                 ├─ she  … is の主語
                 └─ (tall)  … is の補語（主語を説明する）（＝tall）
        """)
  }

  @Test func theModalSitsWhereModalsSit() {
    let sentence = He { Run() }.adverb { Quickly().degree { As { He { Can() } } } }
    #expect(
      type(of: sentence)
        == SubjectPredicate<
          UnstatedTense, He,
          ModifiedVerb<
            VerbFrame<RunVerb, SV, Subjectless>, Graded<Quickly, As<ComparisonClause<EndsWithModal<He, Can>>>>
          >, Affirmative, SimpleAspect, Complete
        >.self)
    #expect(MemoryLayout.size(ofValue: sentence) == 0)
  }

  @Test func adverbGoesWhereItsKindBelongs() {
    let run = He { Run() }
    #expect(text(run.adverb { Always() }) == "He always runs.")
    #expect(text(run.adverb { Also() }) == "He also runs.")
    #expect(text(run.adverb { Home() }) == "He runs home.")
    #expect(text(run.adverb { Soon() }.modal(Will())) == "He will run soon.")
    #expect(type(of: run.adverb { Quickly() }) == type(of: run.manner(Quickly(), at: .end)))
    #expect(type(of: run.adverb { Always() }) == type(of: run.frequency(Always())))
    #expect(type(of: He { Run().adverb { Quickly() } }) == type(of: run.adverb { Quickly() }))
    #expect(type(of: run.adverb { Here() }) == type(of: run.place(Here())))
  }

  @Test func insidePrint() {
    #expect(
      "\(She { Reply() }.adverb { Soon().degree { As { Possible() } } }.render())" == "She replies as soon as possible."
    )
  }
}
