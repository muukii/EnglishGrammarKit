import EnglishGrammarKit
import Testing

/// "help" takes a verb with or without "to". "get to" has two kinds of "to".
@Suite struct HelpAndGetTests {
  @Test func helpDo() {
    let carry = Carry { The { Box() } }
    #expect(She { Help { carry } }.tense(.past).render().text == "She helped carry the box.")
    #expect(She { Help { ToInfinitive { carry } } }.tense(.past).render().text == "She helped to carry the box.")
    #expect(She { Help { carry } }.question().tense(.past).render().text == "Did she help carry the box?")
    #expect(She { Help { carry } }.negative(.contracted).tense(.past).render().text == "She didn't help carry the box.")
    #expect(She { Help { carry } }.perfect().tense(.present).render().text == "She has helped carry the box.")
    #expect(She { Want { ToInfinitive { Help { carry } } } }.render().text == "She wants to help carry the box.")
  }

  @Test func helpHimDo() {
    let carry = Carry { The { Box() } }
    #expect(
      She {
        Help {
          He()
          carry
        }
      }.tense(.past).render().text == "She helped him carry the box.")
    #expect(
      I {
        See {
          The { Man() }.that { man in
            She {
              Help {
                man
                carry
              }
            }.tense(.past)
          }
        }
      }.tense(.past).render().text == "I saw the man that she helped carry the box.")
    #expect(She { Help { He() } }.render().text == "She helps him.")
    #expect(She { Help() }.render().text == "She helps.")
  }

  @Test func getToDo() {
    #expect(I { Get { ToInfinitive { See { She() } } } }.tense(.past).render().text == "I got to see her.")
    #expect(
      You { Get { ToInfinitive { See { She() } } } }.question().tense(.past).render().text == "Did you get to see her?")
    #expect(
      I { Get { ToInfinitive { See { She() } } } }.perfect().tense(.present).render().text == "I have gotten to see her.")
  }

  @Test func getToDoing() {
    #expect(We { Get { To { Gerund { Talk() } } } }.tense(.past).render().text == "We got to talking.")
    #expect(We { Get { To { The { City() } } } }.tense(.past).render().text == "We got to the city.")
    #expect(We { Get { To { School() } } }.tense(.past).render().text == "We got to school.")
    #expect(She { Get { A { Phone() } } }.tense(.past).render().text == "She got a phone.")
  }

  @Test func lookForwardTo() {
    #expect(
      She { LookForward { To { Gerund { See { He() } } } } }.render().text == "She looks forward to seeing him.")
    #expect(She { LookForward { To { The { Movie() } } } }.render().text == "She looks forward to the movie.")
    #expect(
      What { thing in She { LookForward { To { thing } } } }.render().text == "What does she look forward to?")
  }

  /// The two kinds of "to" are different types, and different parts of the tree.
  @Test func twoKindsOfTo() {
    #expect(
      We { Get { ToInfinitive { Talk() } } }.tense(.past).render().tree.treeDescription
        == """
        got  … 文の中心
        ├─ We  … got の主語
        └─ talk  … got の目的語
           └─ to  … talk を to 不定詞にする
        """)
    #expect(
      We { Get { To { Gerund { Talk() } } } }.tense(.past).render().tree.treeDescription
        == """
        got  … 文の中心
        ├─ We  … got の主語
        └─ to  … got にかかる前置詞句
           └─ talking  … to の目的語
        """)
  }
}
