import EnglishGrammarKit
import Testing

/// The three uses of the to-infinitive. Each one is a protocol that `ToInfinitive` conforms to.
@Suite struct InfinitiveTests {

  @Test func nominal() {
    let toBuy = ToInfinitive { Buy { A { Gift() } } }
    #expect(She { Want { toBuy } }.render().text == "She wants to buy a gift.")
    #expect(She { Like { toBuy } }.tense(Past()).render().text == "She liked to buy a gift.")
    #expect(toBuy { Be { Stressful() } }.render().text == "To buy a gift is stressful.")
    #expect(The { Problem() }.predicate { Be { toBuy } }.render().text == "The problem is to buy a gift.")
  }

  @Test func adjectival() {
    let sentence = She { Buy { A { Book() }.to { book in Read { book } } } }.tense(Past()).render()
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
      I { Want { A { Friend() }.to { friend in friend { Help { I() } } } } }.render().text
        == "I want a friend to help me.")
    #expect(
      I { Want { Someone().to { someone in Talk().to { someone } } } }.render().text == "I want someone to talk to.")
    #expect(
      I { Want { Music().to { music in Listen { To { music } } } } }.render().text == "I want music to listen to.")
    #expect(
      I {
        Want {
          Something().to { something in
            Give {
              She()
              something
            }
          }
        }
      }.render().text
        == "I want something to give her.")
  }

  @Test func adverbial() {
    #expect(She { Come() }.purpose { See { He() } }.tense(Past()).render().text == "She came to see him.")
  }

  @Test func gerundOrInfinitive() {
    let buying = Gerund { Buy { Gift().plural() } }
    #expect(She { Enjoy { buying } }.render().text == "She enjoys buying gifts.")
    #expect(She { Like { buying } }.render().text == "She likes buying gifts.")
    #expect(She { Talk() }.about { buying }.render().text == "She talks about buying gifts.")
    #expect(She { Discuss { buying } }.tense(Past()).render().text == "She discussed buying gifts.")
    #expect(
      She { Help { ToInfinitive { Open { The { Box() } } } } }.render().text == "She helps to open the box.")
    #expect(The { Problem() }.predicate { Be { buying } }.render().text == "The problem is buying gifts.")
  }

  /// A gerund can also be the object that a complement describes.
  @Test func gerundWithComplement() {
    let buying = Gerund { Buy { Gift().plural() } }
    #expect(
      She {
        Make {
          buying
          Stressful()
        }
      }.tense(Past()).render().text
        == "She made buying gifts stressful.")
    #expect(
      She {
        Call {
          buying
          A { Problem() }
        }
      }.render().text == "She calls buying gifts a problem.")
    #expect(
      FormalIt {
        Be {
          Good()

          ToInfinitive {
            Make {
              buying
              Interesting()
            }
          }
        }
      }.render().text
        == "It is good to make buying gifts interesting.")
    #expect(
      Who { person in
        person {
          Make {
            buying
            Stressful()
          }
        }
      }.render().text == "Who makes buying gifts stressful?")
  }

  /// A preposition can lose its object after the tense or the modal is decided.
  @Test func strandedAfterTense() {
    let table = The { Table() }.that(.omitted) { table in He { Leave { It() } }.tense(Past()).on { table } }
    #expect(I { See { table } }.render().text == "I see the table he left it on.")
    let friend = The { Friend() }.who { friend in She { Talk() }.modal(Can()).to { friend } }
    #expect(I { See { friend } }.render().text == "I see the friend who she can talk to.")
    #expect(What { thing in She { Talk() }.about { thing } }.tense(Past()).render().text == "What did she talk about?")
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
    phrase(The { Phone() })
    phrase(Phone().plural().old())
    phrase(On { The { Table() } })
    phrase(Buy { A { Gift() } })
    phrase(Buy { A { Gift() } }.perfect())
    phrase(ToInfinitive { Buy { A { Gift() } } })
    // One word is enough for these to be a phrase.
    word(Music())
    phrase(Music())
    word(She())
    phrase(She())

    let left = He { Leave() }.tense(Past())
    clause(left)
    #expect(text(left) == "He left.")
    #expect(text(left.negative().question()) == "Did he not leave?")
    #expect(text(What { thing in He { Buy { thing } } }) == "What does he buy?")
    #expect(text(left.but { She { Come() }.modal(Can()) }) == "He left, but she can come.")
  }

  @Test func whatItDoes() {
    let infinitive = ToInfinitive { Buy { A { Gift() } } }
    nominal(infinitive)
    adjectival(infinitive)
    adverbial(infinitive)

    nominal(Gerund { Buy { A { Gift() } } })
    adjectival(On { The { Table() } })
    adverbial(On { The { Table() } })
    adjectival(Old())
    complement(Asleep())
    adverbial(Quickly())
    adverbial(Last { Night() })
    nominal(She())
    complement(A { Teacher() })
  }
}
