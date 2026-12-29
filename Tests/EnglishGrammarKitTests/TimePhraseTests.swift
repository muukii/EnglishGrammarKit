import Testing

import EnglishGrammarKit

private func text(_ sentence: some Sentence) -> String { sentence.render().text }

@Suite struct TimePhraseTests {
  @Test func determinersAndNounsMakeTimes() {
    #expect(text(She { Work() }.tense(Present { Every { Day() } })) == "She works every day.")
    #expect(text(She { Work() }.tense(Past { Every { Day() } })) == "She worked every day.")
    #expect(text(She { Leave() }.tense(Past { Last { Night() } })) == "She left last night.")
    #expect(text(She { Leave() }.tense(Past { Last { Week() } })) == "She left last week.")
    #expect(text(She { Leave() }.tense(Past { This { Morning() } })) == "She left this morning.")
    #expect(text(She { Work() }.tense(Present { This { Month() } })) == "She works this month.")
    #expect(text(She { Work() }.perfect().tense(Present { This { Year() } })) == "She has worked this year.")
  }

  @Test func theyAreStillNounPhrases() {
    #expect(text(Last { Night() }.predicate { Be { Great() } }.tense(Past())) == "Last night was great.")
    #expect(text(She { Like { Every { Day() } } }) == "She likes every day.")
    #expect(text(She { Work() }.in { The { Morning() } }) == "She works in the morning.")
    #expect(text(She { Work() }.tense(Present { Every { Day().adjective(Busy()) } })) == "She works every busy day.")
  }

  @Test func oneTypeForBothWays() {
    #expect(type(of: Last { Night() }) == type(of: Last { Night() }))
    #expect(type(of: Every { Day() }) == DeterminedNoun<Day, Every>.self)
  }

  @Test func timeStaysLast() {
    #expect(
      text(She { Go() }.place(Home()).tense(Past { Last { Night() } }).purpose { Sleep() })
        == "She went home last night to sleep.")
    #expect(text(She { Go() }.tense(Past { Last { Night() } }).question()) == "Did she go last night?")
  }

  @Test func theTreeShowsBothWords() {
    #expect(
      She { Leave() }.tense(Past { Last { Night() } }).render().tree.treeDescription == """
        left  … 文の中心
        ├─ She  … left の主語
        └─ night  … いつ left か
           └─ last  … night を限定する
        """)
  }
}
