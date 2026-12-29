import EnglishGrammarKit
import Testing

/// Every word and every relation is in the type of this value.
private let giftSentence =
  Gerund { Buy { Gift().plural() } }.predicate { Be { Stressful() } }
  .modal(Can())
  .but {
    FormalIt {
      Be {
        Great()

        ToInfinitive {
          Watch {
            Someone()

            Open {
              A { Gift() }.that(.omitted) { gift in
                You {
                  Buy {
                    TheySingular()
                    gift
                  }
                }.perfect(.contracted)
              }
            }
          }
          .purpose { See { Their { Reaction() } } }
        }
      }
    }
    .modal(Can())
    .focus(Also())
  }

@Suite struct GiftSentenceTests {

  @Test func text() {
    #expect(
      giftSentence.render().text
        == "Buying gifts can be stressful, but it can also be great to watch someone open a gift you've bought them to see their reaction."
    )
  }

  @Test func tree() {
    #expect(
      giftSentence.render().tree.treeDescription == """
        be  … 文の中心
        ├─ Buying  … be の主語
        │  └─ gifts  … Buying の目的語
        ├─ can  … be を助けて、時制や可能性、疑問などを表す
        ├─ stressful  … be の補語（主語を説明する）
        └─ be  … be の文と対等につながる文
           ├─ but  … be の文を前の文につなぐ
           ├─ it  … be の形式主語（本当の主語の代わり）（＝watch）
           ├─ can  … be を助けて、時制や可能性、疑問などを表す
           ├─ also  … be に「〜も」などの意味を足す
           ├─ great  … be の補語（主語を説明する）
           └─ watch  … be の本当の主語
              ├─ to  … watch を to 不定詞にする
              ├─ someone  … watch の目的語
              ├─ open  … watch の補語（目的語を説明する）
              │  └─ gift  … open の目的語
              │     ├─ a  … gift を限定する
              │     └─ bought  … どの gift かを説明する節
              │        ├─ you  … bought の主語
              │        ├─ 've  … bought を助けて、時制や可能性、疑問などを表す
              │        ├─ them  … bought の間接目的語（受け手）
              │        └─ (gift)  … bought の目的語（＝gift）
              └─ see  … 何のために watch か
                 ├─ to  … see を to 不定詞にする
                 └─ reaction  … see の目的語
                    └─ their  … reaction を限定する
        """)
  }

  /// A value without any bits has nothing to say beyond its type.
  @Test func everythingIsInTheType() {
    #expect(MemoryLayout.size(ofValue: giftSentence) == 0)

    let type = String(describing: type(of: giftSentence))
    for word in [
      "BuyVerb", "Gift", "PluralNoun", "Gerund", "Can", "BeVerb", "Stressful", "But", "FormalSVC", "Also", "Great",
      "ToInfinitive", "WatchVerb", "Someone", "BareInfinitive", "OpenVerb", "IndefiniteArticle", "OmittedPronoun",
      "You", "ContractedHave", "TheySingular", "SeeVerb", "Their", "Reaction",
    ] {
      #expect(type.contains(word), "\(word)")
    }
  }

  /// Subject first, and the modifiers in another order: still the same type.
  @Test func subjectFirst() {
    var sentence = giftSentence
    sentence = Gerund { Buy { Gift().plural() } }.predicate { Be { Stressful() } }
      .modal(Can())
      .but {
        FormalIt {
          Be {
            Great()

            ToInfinitive {
              Watch {
                Someone()

                Open {
                  A { Gift() }.that(.omitted) { gift in
                    You {
                      Buy {
                        TheySingular()
                        gift
                      }
                    }.perfect(.contracted)
                  }
                }
              }
              .purpose { See { Their { Reaction() } } }
            }
          }
          .focus(Also())
        }
        .modal(Can())
      }
    #expect(sentence.render() == giftSentence.render())
  }

  /// The same sentence, with its structure as nested closures.
  @Test func nested() {
    var sentence = giftSentence
    sentence = Gerund { Buy { Gift().plural() } }
      .predicate { Be { Stressful() } }
      .modal(Can())
      .but {
        FormalIt {
          Be {
            Great()
            ToInfinitive {
              Watch {
                Someone()
                Open {
                  A { Gift() }.that(.omitted) { gift in
                    You {
                      Buy {
                        TheySingular()
                        gift
                      }
                    }
                    .perfect(.contracted)
                  }
                }
              }
              .purpose { See { Their { Reaction() } } }
            }
          }
        }
        .modal(Can())
        .focus(Also())
      }
    #expect(sentence.render() == giftSentence.render())
  }
}
