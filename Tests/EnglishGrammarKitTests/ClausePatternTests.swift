import EnglishGrammarKit
import Testing

@Suite struct ClausePatternTests {

  @Test func fivePatterns() {
    #expect(She { Sleep() }.render().text == "She sleeps.")
    #expect(She { Look { Happy() } }.render().text == "She looks happy.")
    #expect(She { Like { Music() } }.render().text == "She likes music.")
    #expect(
      She {
        Give {
          He()
          A { Book() }
        }
      }.tense(Past()).render().text
        == "She gave him a book.")
    #expect(
      She {
        Make {
          He()
          Happy()
        }
      }.tense(Past()).render().text == "She made him happy.")
  }

  /// SVOO and SVOC can look the same. Only the structure tells them apart.
  @Test func sameWordsDifferentPatterns() {
    let forHim = She { Make(indirectObject: He(), directObject: A { Teacher() }) }.tense(Past()).render()
    let intoOne = She { Make(object: He(), complement: A { Teacher() }) }.tense(Past()).render()

    #expect(forHim.text == "She made him a teacher.")
    #expect(intoOne.text == forHim.text)
    #expect(forHim.tree.children.map(\.role) == [.subject, .indirectObject, .object])
    #expect(intoOne.tree.children.map(\.role) == [.subject, .object, .objectComplement])
  }

  @Test func theOtherWayToGive() {
    #expect(
      She {
        Give {
          It()
          To { He() }
        }
      }.tense(Past()).render().text == "She gave it to him.")
    #expect(She { Buy { It() } }.for { He() }.tense(Past()).render().text == "She bought it for him.")
  }

  @Test func complementsAgreeWhenBothArePeople() {
    #expect(She { Be { A { Teacher() } } }.render().text == "She is a teacher.")
    #expect(They { Be { Teacher().plural() } }.render().text == "They are teachers.")
    #expect(TheySingular { Be { A { Teacher() } } }.render().text == "They are a teacher.")
    #expect(You { Be { A { Teacher() } } }.render().text == "You are a teacher.")
    #expect(YouPlural { Be { Teacher().plural() } }.render().text == "You are teachers.")
    #expect(He { Become { A { Student() } } }.tense(Past()).render().text == "He became a student.")
  }

  @Test func complementsCanDisagreeOtherwise() {
    #expect(They { Be { A { Team() } } }.render().text == "They are a team.")
    #expect(
      The { Problem() }.predicate { Be { My { Friend().plural() } } }.render().text == "The problem is my friends.")
    #expect(
      She { Make(object: They(), complement: A { Team() }) }.tense(Past()).render().text == "She made them a team.")
  }

  /// A gap elsewhere in the clause changes nothing about its complement.
  @Test func complementsNextToAGap() {
    #expect(
      I { See { The { Teacher() }.who { teacher in teacher { Make(object: They(), complement: A { Team() }) } } } }
        .tense(Past()).render().text == "I saw the teacher who made them a team.")
    #expect(
      I {
        See {
          The { Student().plural() }.that { student in
            She {
              Make {
                student
                A { Team() }
              }
            }
          }
        }
      }
      .tense(Past()).render().text == "I saw the students that she made a team.")
    #expect(
      I {
        See {
          The { Man() }.that { man in
            She {
              Make {
                man
                A { Teacher() }
              }
            }
          }
        }
      }
      .tense(Past()).render().text == "I saw the man that she made a teacher.")
  }

  @Test func predicateOnlyAdjectives() {
    #expect(The { Child() }.predicate { Be { Asleep() } }.render().text == "The child is asleep.")
    #expect(She { Look { Afraid() } }.render().text == "She looks afraid.")
  }

  @Test func prepositionalVerbs() {
    #expect(She { Listen { To { Music() } } }.manner(Quietly()).render().text == "She quietly listens to music.")
    #expect(I { Wait { For { He() } } }.tense(Past(Yesterday())).render().text == "I waited for him yesterday.")
    #expect(He { Look { At { The { Phone() } } } }.render().text == "He looks at the phone.")
    #expect(She { Reply { To { My { Email() } } } }.tense(Past()).render().text == "She replied to my email.")
    #expect(
      I { Like { The { Music() }.that { music in She { Listen { To { music } } } } } }.render().text
        == "I like the music that she listens to.")
  }

  @Test func recipients() {
    #expect(She { Write { To { He() } } }.tense(Past()).render().text == "She wrote to him.")
    #expect(
      She {
        Write {
          A { Letter() }
          To { He() }
        }
      }.tense(Past()).render().text == "She wrote a letter to him.")
    #expect(
      Who { person in
        She {
          Give {
            The { Book() }
            To { person }
          }
        }
      }.tense(Past()).render().text == "Who did she give the book to?")
    #expect(
      What { thing in
        She {
          Give {
            thing
            To { He() }
          }
        }
      }.tense(Past()).render().text == "What did she give to him?")
  }

  @Test func directions() {
    #expect(She { Arrive() }.place(Home()).tense(Past()).render().text == "She arrived home.")
    #expect(She { Arrive() }.at { The { School() } }.tense(Past()).render().text == "She arrived at the school.")
  }

  @Test func places() {
    #expect(
      She {
        Put {
          It()
          On { The { Table() } }
        }
      }.tense(Past()).render().text == "She put it on the table.")
    #expect(The { Phone() }.predicate { Be { On { The { Table() } } } }.render().text == "The phone is on the table.")
    #expect(She { Be { At { School() } } }.render().text == "She is at school.")
  }

  @Test func topics() {
    #expect(
      She { Talk() }.to { He() }.about { The { Movie() } }.tense(Past()).render().text
        == "She talked to him about the movie.")
    #expect(They { Discuss { The { Movie() } } }.tense(Past()).render().text == "They discussed the movie.")
  }

  @Test func oneVerbInSeveralPatterns() {
    #expect(She { Read() }.render().text == "She reads.")
    #expect(She { Read { A { Book() } } }.render().text == "She reads a book.")
    #expect(
      She {
        Read {
          He()
          A { Book() }
        }
      }.render().text == "She reads him a book.")
  }

  @Test func gapsInEveryPattern() {
    #expect(
      The { Book() }.that { book in
        She {
          Give {
            He()
            book
          }
        }.tense(Past())
      }.predicate { Be { Old() } }
        .render().text == "The book that she gave him is old.")
    #expect(
      I {
        See {
          The { Man() }.that { man in
            She {
              Make {
                man
                Happy()
              }
            }
          }
        }
      }.tense(Past()).render().text
        == "I saw the man that she made happy.")
    #expect(
      The { Phone() }.that(.omitted) { phone in
        She {
          Put {
            phone
            On { The { Table() } }
          }
        }.tense(Past())
      }.predicate { Be { New() } }
        .render().text == "The phone she put on the table is new.")
    #expect(
      I { See { The { Man().plural() }.who { man in man { Be { Teacher().plural() } } } } }.render().text
        == "I see the men who are teachers.")
  }
}
