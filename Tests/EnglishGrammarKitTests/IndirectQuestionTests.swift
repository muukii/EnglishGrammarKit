import EnglishGrammarKit
import Testing

/// A question inside a verb keeps the word order of a statement.
@Suite struct IndirectQuestionTests {
  @Test func whatAndWho() {
    let bought = What { thing in She { Buy { thing } } }.tense(.past)
    #expect(bought.render().text == "What did she buy?")
    #expect(I { Know { bought } }.render().text == "I know what she bought.")
    #expect(I { Know { bought } }.negative().render().text == "I do not know what she bought.")
    #expect(You { Know { bought } }.question().render().text == "Do you know what she bought?")
    #expect(
      I { Know { Who { person in person { Leave { The { Phone() } } } }.tense(.past) } }.render().text
        == "I know who left the phone.")
    #expect(I { Know { What { thing in It { Be { thing } } } } }.render().text == "I know what it is.")
    #expect(
      I { Wonder { What { thing in She { Listen { To { thing } } } } } }.render().text
        == "I wonder what she listens to.")
  }

  @Test func whether() {
    #expect(She { Wonder { He { Come() }.question().modal(.can) } }.render().text == "She wonders whether he can come.")
    #expect(She { Know { He { Be { Busy() } }.question() } }.render().text == "She knows whether he is busy.")
    #expect(
      I { Wonder { She { Buy { It() } }.question().tense(.past) } }.render().text == "I wonder whether she bought it.")
    #expect(
      I { Wonder { She { Buy { It() } }.negative(.contracted).question().tense(.past) } }.render().text
        == "I wonder whether she didn't buy it.")
    #expect(
      I { Wonder { She { Buy { It() } }.perfect().question() } }.render().text == "I wonder whether she has bought it.")
  }

  @Test func withAPerson() {
    #expect(
      She { Ask { He(); What { thing in They { Want { thing } } } } }.tense(.past).render().text
        == "She asked him what they wanted.")
    #expect(
      She { Ask { The { Man() }; He { Come() }.question().modal(.could) } }.tense(.past).render().text
        == "She asked the man whether he could come.")
    #expect(She { Ask { What { thing in It { Be { thing } } } } }.render().text == "She asks what it is.")
  }

  @Test func theOuterTenseReachesTheQuestion() {
    #expect(
      I { Know { What { thing in She { Want { thing } } } } }.tense(.past).render().text == "I knew what she wanted.")
    #expect(
      I { Know { What { thing in She { Want { thing } } }.tense(.present) } }.tense(.past).render().text
        == "I knew what she wants.")
  }

  @Test func insideOtherParts() {
    #expect(
      She { Want { ToInfinitive { Know { What { thing in He { Buy { thing } } }.tense(.past) } } } }.render().text
        == "She wants to know what he bought.")
    #expect(
      I { Know { Who { person in person { Wonder { What { thing in She { Buy { thing } } }.tense(.past) } } } } }
        .render().text == "I know who wonders what she bought.")
    #expect(
      I { See { The { Man() }.who { man in man { Know { What { thing in It { Be { thing } } } } } } } }.render().text
        == "I see the man who knows what it is.")
    #expect(She { Discuss { He { Come() }.question().modal(.can) } }.render().text == "She discusses whether he can come.")
  }

  @Test func otherUsesOfTheVerbs() {
    #expect(I { Know { The { Man() } } }.render().text == "I know the man.")
    #expect(I { Know() }.render().text == "I know.")
    #expect(I { Wonder() }.about { The { Phone() } }.render().text == "I wonder about the phone.")
    #expect(She { Ask { He() } }.tense(.past).render().text == "She asked him.")
  }

  @Test func tree() {
    let sentence = She { Wonder { He { Come() }.question().modal(.can) } }.render()
    #expect(
      sentence.tree.treeDescription == """
        wonders  … 文の中心
        ├─ She  … wonders の主語
        └─ come  … wonders の目的語
           ├─ whether  … come の節が「〜かどうか」という問いだと示す
           ├─ he  … come の主語
           └─ can  … come を助けて、時制や可能性、疑問などを表す
        """)
    let bought = I { Know { What { thing in She { Buy { thing } } }.tense(.past) } }
    #expect(
      bought.render().tree.treeDescription == """
        know  … 文の中心
        ├─ I  … know の主語
        └─ bought  … know の目的語
           ├─ what  … bought の目的語
           └─ she  … bought の主語
        """)
    #expect(
      String(describing: type(of: bought))
        == "SubjectPredicate<UnstatedTense, I, VerbFrame<KnowVerb, SVO<IndirectQuestion<SubjectPredicate<Question<WhatWord, Past<NoTime>>, She, VerbFrame<BuyVerb, SVO<Gap<Something>>, SubjectlessMissingObject<Something>>, Affirmative, SimpleAspect, Asked>>>, Subjectless>, Affirmative, SimpleAspect, Complete>"
    )
  }
}
