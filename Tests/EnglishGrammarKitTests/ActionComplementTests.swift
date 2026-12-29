import Testing

import EnglishGrammarKit

private func text(_ sentence: some Sentence) -> String { sentence.render().text }

@Suite struct ActionComplementTests {
  private let allHeDid = All().that(.omitted) { all in He { Do { all } }.tense(Past()) }

  @Test func theActionFollowsBe() {
    #expect(
      text(
        All().that(.omitted) { all in He { Do { all } }.perfect().tense(Present()) }
          .predicate { Be { Treat { You() }.to { A { Coffee().serving() } } } }
          .tense(Past())) == "All he has done was treat you to a coffee.")
    #expect(text(allHeDid.predicate { Be { Treat { You() } } }.tense(Past())) == "All he did was treat you.")
    #expect(text(allHeDid.predicate { Be { ToInfinitive { Treat { You() } } } }.tense(Past())) == "All he did was to treat you.")
    #expect(
      text(
        All().that { all in I { Do { all } }.modal(Could()) }.predicate { Be { Watch { He() } } }.tense(Past()))
        == "All that I could do was watch him.")
    #expect(
      text(Something().that { something in She { Do { something } } }.predicate { Be { Buy { A { Phone() } } } })
        == "Something that she does is buy a phone.")
  }

  @Test func questionsAndNegatives() {
    #expect(text(allHeDid.predicate { Be { Treat { You() } } }.tense(Past()).question()) == "Was all he did treat you?")
    #expect(text(allHeDid.predicate { Be { Treat { You() } } }.negative().tense(Past())) == "All he did was not treat you.")
  }

  @Test func everyWayOfWritingHasTheSameType() {
    let nested = allHeDid.predicate { Be { Treat { You() } } }
    #expect(type(of: nested) == type(of: allHeDid.predicate(Be(complement: Treat(object: You())))))
    #expect(type(of: nested) == type(of: Be(subject: allHeDid, complement: Treat(object: You()))))
    #expect(MemoryLayout.size(ofValue: nested) == 0)
  }

  @Test func allIsAnOrdinarySubjectToo() {
    #expect(text(allHeDid.predicate { Be { Great() } }.tense(Past())) == "All he did was great.")
    #expect(text(She { Do { All().that(.omitted) { all in She { Want { all } } } } }) == "She does all she wants.")
  }

  @Test func servings() {
    #expect(text(She { Buy { Coffee().serving().plural() } }) == "She buys coffees.")
    #expect(text(She { Buy { Coffee() } }) == "She buys coffee.")
  }

  @Test func theTreeShowsWhatDoLeavesOpen() {
    #expect(
      allHeDid.predicate { Be { Treat { You() } } }.tense(Past()).render().tree.treeDescription == """
        was  … 文の中心
        ├─ All  … was の主語
        │  └─ did  … どの All かを説明する節
        │     ├─ he  … did の主語
        │     └─ (All)  … did の目的語（＝All）
        └─ treat  … was の補語（主語を説明する）
           └─ you  … treat の目的語
        """)
  }
}
