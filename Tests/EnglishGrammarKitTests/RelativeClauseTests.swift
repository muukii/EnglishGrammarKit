import EnglishGrammarKit
import Testing

@Suite struct RelativeClauseTests {

  @Test func missingObject() {
    let sentence = She {
      PickUp {
        The { Phone() }
          .old()
          .that { phone in
            He { Leave { phone } }
              .tense(Past())
              .on { The { Table() } }
          }
      }
    }
    .tense(Past())
    .manner(Quickly())
    .render()

    #expect(sentence.text == "She quickly picked up the old phone that he left on the table.")
    #expect(
      sentence.tree.treeDescription == """
        picked up  … 文の中心
        ├─ She  … picked up の主語
        ├─ quickly  … どのように picked up か
        └─ phone  … picked up の目的語
           ├─ the  … phone を限定する
           ├─ old  … どんな phone か
           └─ left  … どの phone かを説明する節
              ├─ that  … left の目的語（＝phone）
              ├─ he  … left の主語
              └─ on  … left にかかる前置詞句
                 └─ table  … on の目的語
                    └─ the  … table を限定する
        """)
  }

  @Test func missingSubject() {
    let sentence = I { See { The { Student() }.who { student in student { Study { English() } } } } }
    #expect(sentence.render().text == "I see the student who studies English.")
  }

  @Test func missingPrepositionObject() {
    let sentence = The { Table() }.that { table in
      He { Leave { The { Phone() } } }.tense(Past()).on { table }
    }.predicate { Be { Old() } }
      .render()

    #expect(sentence.text == "The table that he left the phone on is old.")
    // "that" belongs to "on", not to "left".
    let that = sentence.tree.first { $0.text == "that" }!
    #expect(that.role == .prepositionObject)
    #expect(sentence.head(of: that)?.text == "on")
    #expect(sentence.tree.first { $0.id == that.referentID }?.text == "table")
  }

  @Test func omittedPronoun() {
    let sentence = The { Phone() }.that(.omitted) { phone in He { Leave { phone } }.tense(Past()) }.predicate {
      Be { Old() }
    }
    .render()

    #expect(sentence.text == "The phone he left is old.")
    let gap = sentence.tree.first { $0.tokenIDs.isEmpty }!
    #expect(gap.text == "(phone)")
    #expect(gap.role == .object)
  }

  @Test func agreementReachesTheClause() {
    let students = The { Student().plural() }.who { student in student { Study() } }
    #expect(students { Be { Busy() } }.render().text == "The students who study are busy.")

    let student = The { Student() }.who { student in student { Study() } }
    #expect(student { Be { Busy() } }.render().text == "The student who studies is busy.")
  }

  @Test func tenseFlowsIn() {
    let leftPhone = The { Phone() }.that { phone in He { Leave { phone } } }
    #expect(She { PickUp { leftPhone } }.tense(Past()).render().text == "She picked up the phone that he left.")

    // The tense closest to the verb wins.
    let own = The { Phone() }.that { phone in He { Like { phone } }.tense(Present()) }
    #expect(She { PickUp { own } }.tense(Past()).render().text == "She picked up the phone that he likes.")
  }

  @Test func negationQuestionAndTimeStayOutside() {
    let leftPhone = The { Phone() }.that { phone in He { Leave { phone } } }
    #expect(
      She { PickUp { leftPhone } }.negative().question().tense(Past(Yesterday())).render().text
        == "Did she not pick up the phone that he left yesterday?")
  }

  @Test func negationInside() {
    let sentence = I { Like { The { Man() }.who { man in man { Like { Dog().plural() } }.negative(.contracted) } } }
    #expect(sentence.render().text == "I like the man who doesn't like dogs.")
  }

  @Test func nested() {
    let sentence = I {
      See {
        The { Man() }.who { man in
          man { Buy { The { Phone() }.that { phone in She { Leave { phone } } } } }
        }
      }
    }
    .tense(Past())
    #expect(sentence.render().text == "I saw the man who bought the phone that she left.")
  }

  /// The inner clause uses its own gap, and the outer gap waits for its place outside.
  @Test func nestedGaps() {
    let sentence = I {
      See {
        The { Phone() }.that { phone in
          The { Man() }.who { man in man { Leave() } }.predicate {
            Give {
              She()
              phone
            }
          }
        }
      }
    }
    .tense(Past())
    #expect(sentence.render().text == "I saw the phone that the man who left gave her.")
  }

  @Test func insideAQuestion() {
    let sentence = What { what in
      He {
        Give {
          what
          To { The { Friend() }.who { friend in friend { Come() } } }
        }
      }
    }
    .tense(Past())
    #expect(sentence.render().text == "What did he give to the friend who came?")
  }

  /// The preposition stays inside the verb, and only its object moves away.
  @Test func objectOfTheVerbsPreposition() {
    #expect(
      I { Like { The { Music() }.that { music in She { Listen { To { music } } } } } }.render().text
        == "I like the music that she listens to.")
    #expect(
      I { See { The { Table() }.that { table in The { Phone() }.predicate { Be { On { table } } } } } }.render().text
        == "I see the table that the phone is on.")
    let table = The { Table() }.that { table in
      She {
        Put {
          It()
          On { table }
        }
      }
    }
    #expect(I { See { table } }.render().text == "I see the table that she puts it on.")
    #expect(What { thing in She { Look { At { thing } } } }.tense(Past()).render().text == "What did she look at?")
  }
}
