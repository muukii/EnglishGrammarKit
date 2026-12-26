import SentenceKit
import Testing

@Suite struct RelativeClauseTests {

  @Test func missingObject() {
    let sentence = PickUp(
      subject: She(),
      object: Phone()
        .the()
        .old()
        .that { phone in
          Leave(subject: He(), object: phone)
            .tense(.past)
            .on(Table().the())
        }
    )
    .tense(.past)
    .manner(.quickly)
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
    let sentence = See(
      subject: I(),
      object: Student().the().who { student in Study(subject: student, object: English()) }
    )
    #expect(sentence.render().text == "I see the student who studies English.")
  }

  @Test func missingPrepositionObject() {
    let sentence = Be(
      subject: Table().the().that { table in
        Leave(subject: He(), object: Phone().the()).tense(.past).on(table)
      },
      complement: .old
    )
    .render()

    #expect(sentence.text == "The table that he left the phone on is old.")
    // "that" belongs to "on", not to "left".
    let that = sentence.tree.first { $0.text == "that" }!
    #expect(that.role == .prepositionObject)
    #expect(sentence.head(of: that)?.text == "on")
    #expect(sentence.tree.first { $0.id == that.referentID }?.text == "table")
  }

  @Test func omittedPronoun() {
    let sentence = Be(
      subject: Phone().the().that(.omitted) { Leave(subject: He(), object: $0).tense(.past) },
      complement: .old
    )
    .render()

    #expect(sentence.text == "The phone he left is old.")
    let gap = sentence.tree.first { $0.tokenIDs.isEmpty }!
    #expect(gap.text == "(phone)")
    #expect(gap.role == .object)
  }

  @Test func agreementReachesTheClause() {
    // The number is decided outside of the clause, after it was written.
    let students = Student().who { Study(subject: $0) }.plural().the()
    #expect(Be(subject: students, complement: .busy).render().text == "The students who study are busy.")

    let student = Student().who { Study(subject: $0) }.the()
    #expect(Be(subject: student, complement: .busy).render().text == "The student who studies is busy.")
  }

  @Test func tenseFlowsIn() {
    let phone = Phone().the().that { Leave(subject: He(), object: $0) }
    #expect(PickUp(subject: She(), object: phone).tense(.past).render().text == "She picked up the phone that he left.")

    // The tense closest to the verb wins.
    let own = Phone().the().that { Like(subject: He(), object: $0).tense(.present) }
    #expect(PickUp(subject: She(), object: own).tense(.past).render().text == "She picked up the phone that he likes.")
  }

  @Test func negationQuestionAndTimeStayOutside() {
    let phone = Phone().the().that { Leave(subject: He(), object: $0) }
    #expect(
      PickUp(subject: She(), object: phone).negative().question().tense(.past(.yesterday)).render().text
        == "Did she not pick up the phone that he left yesterday?")
  }

  @Test func negationInside() {
    let sentence = Like(
      subject: I(),
      object: Man().the().who { Like(subject: $0, object: Dog().plural()).negative(.contracted) }
    )
    #expect(sentence.render().text == "I like the man who doesn't like dogs.")
  }

  @Test func nested() {
    let sentence = See(
      subject: I(),
      object: Man().the().who { man in
        Buy(subject: man, object: Phone().the().that { phone in Leave(subject: She(), object: phone) })
      }
    )
    .tense(.past)
    #expect(sentence.render().text == "I saw the man who bought the phone that she left.")
  }

  @Test func insideAQuestion() {
    let sentence = What { what in
      Give(subject: He(), object: what).to(Friend().the().who { Come(subject: $0) })
    }
    .tense(.past)
    #expect(sentence.render().text == "What did he give to the friend who came?")
  }
}
