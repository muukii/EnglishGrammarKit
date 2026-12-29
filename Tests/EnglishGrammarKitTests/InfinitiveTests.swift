import EnglishGrammarKit
import Testing

/// The three uses of the to-infinitive. Each one is a protocol that `ToInfinitive` conforms to.
@Suite struct InfinitiveTests {

  @Test func nominal() {
    let toBuy = ToInfinitive(Buy(object: Gift().a()))
    #expect(Want(subject: She(), object: toBuy).render().text == "She wants to buy a gift.")
    #expect(Like(subject: She(), object: toBuy).tense(Past()).render().text == "She liked to buy a gift.")
    #expect(Be(subject: toBuy, complement: Stressful()).render().text == "To buy a gift is stressful.")
    #expect(Be(subject: Problem().the(), complement: toBuy).render().text == "The problem is to buy a gift.")
  }

  @Test func adjectival() {
    let sentence = Buy(subject: She(), object: Book().a().to { Read(object: $0) }).tense(Past()).render()
    #expect(sentence.text == "She bought a book to read.")
    #expect(
      sentence.tree.treeDescription == """
        bought  … 文の中心
        ├─ She  … bought の主語
        └─ book  … bought の目的語
           ├─ a  … book を限定する
           └─ read  … どんな book かを説明する to 不定詞
              ├─ to  … read を to 不定詞にする
              └─ (book)  … read の目的語（＝book）
        """)

    // The noun can be the subject, or the object of a preposition.
    #expect(
      Want(subject: I(), object: Friend().a().to { Help(subject: $0, object: I()) }).render().text
        == "I want a friend to help me.")
    #expect(Want(subject: I(), object: Someone().to { Talk().to($0) }).render().text == "I want someone to talk to.")
    #expect(Want(subject: I(), object: Music().to { Listen(to: $0) }).render().text == "I want music to listen to.")
    #expect(
      Want(subject: I(), object: Something().to { Give(indirectObject: She(), directObject: $0) }).render().text
        == "I want something to give her.")
  }

  @Test func adverbial() {
    #expect(Come(subject: She()).purpose(See(object: He())).tense(Past()).render().text == "She came to see him.")
  }

  @Test func gerundOrInfinitive() {
    let buying = Gerund(Buy(object: Gift().plural()))
    #expect(Enjoy(subject: She(), object: buying).render().text == "She enjoys buying gifts.")
    #expect(Like(subject: She(), object: buying).render().text == "She likes buying gifts.")
    #expect(Talk(subject: She()).about(buying).render().text == "She talks about buying gifts.")
    #expect(Discuss(subject: She(), object: buying).tense(Past()).render().text == "She discussed buying gifts.")
    #expect(
      Help(subject: She(), object: ToInfinitive(Open(object: Box().the()))).render().text == "She helps to open the box.")
    #expect(Be(subject: Problem().the(), complement: buying).render().text == "The problem is buying gifts.")
  }

  /// A gerund can also be the object that a complement describes.
  @Test func gerundWithComplement() {
    let buying = Gerund(Buy(object: Gift().plural()))
    #expect(
      Make(subject: She(), object: buying, complement: Stressful()).tense(Past()).render().text
        == "She made buying gifts stressful.")
    #expect(
      Call(subject: She(), object: buying, complement: Problem().a()).render().text == "She calls buying gifts a problem.")
    #expect(
      Be(subject: FormalIt(), complement: Good(), to: Make(object: buying, complement: Interesting())).render().text
        == "It is good to make buying gifts interesting.")
    #expect(
      Who { Make(subject: $0, object: buying, complement: Stressful()) }.render().text == "Who makes buying gifts stressful?")
  }

  /// A preposition can lose its object after the tense or the modal is decided.
  @Test func strandedAfterTense() {
    let table = Table().the().that(.omitted) { Leave(subject: He(), object: It()).tense(Past()).on($0) }
    #expect(See(subject: I(), object: table).render().text == "I see the table he left it on.")
    let friend = Friend().the().who { Talk(subject: She()).modal(Can()).to($0) }
    #expect(See(subject: I(), object: friend).render().text == "I see the friend who she can talk to.")
    #expect(What { Talk(subject: She()).about($0) }.tense(Past()).render().text == "What did she talk about?")
  }
}

/// What a value is, and what it can do, checked by functions that ask for a protocol.
@Suite struct ConstituentTests {

  private func word(_: some Word) {}
  private func phrase(_: some Phrase) {}
  private func clause(_: some Clause) {}
  private func text(_ sentence: some Sentence) -> String { sentence.render().text }

  private func nominal(_: some Nominal) {}
  private func adjectival(_: some Adjectival) {}
  private func adverbial(_: some Adverbial) {}
  private func complement(_: some Complement) {}

  @Test func whatItIs() {
    word(Phone())
    word(Old())
    word(Quickly())
    phrase(Phone().the())
    phrase(Phone().plural().old())
    phrase(On(Table().the()))
    phrase(Buy(object: Gift().a()))
    phrase(Buy(object: Gift().a()).perfect())
    phrase(ToInfinitive(Buy(object: Gift().a())))
    // One word is enough for these to be a phrase.
    word(Music())
    phrase(Music())
    word(She())
    phrase(She())

    let left = Leave(subject: He()).tense(Past())
    clause(left)
    #expect(text(left) == "He left.")
    #expect(text(left.negative().question()) == "Did he not leave?")
    #expect(text(What { Buy(subject: He(), object: $0) }) == "What does he buy?")
    #expect(text(left.but(Come(subject: She()).modal(Can()))) == "He left, but she can come.")
  }

  @Test func whatItDoes() {
    let infinitive = ToInfinitive(Buy(object: Gift().a()))
    nominal(infinitive)
    adjectival(infinitive)
    adverbial(infinitive)

    nominal(Gerund(Buy(object: Gift().a())))
    adjectival(On(Table().the()))
    adverbial(On(Table().the()))
    adjectival(Old())
    complement(Asleep())
    adverbial(Quickly())
    adverbial(Last { Night() })
    nominal(She())
    complement(Teacher().a())
  }
}
