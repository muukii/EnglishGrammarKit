// *… to watch phone open a gift you've bought them, deep inside a long sentence
// expect: 可算名詞の単数には a / the / my
import EnglishGrammarKit

// The compiler has to find the reason before it gives up on a sentence of this length.
let sentence =
  Gerund {
    Buy {
      Gift().plural()
    }
  }
  .predicate {
    Be {
      Stressful()
    }
  }
  .modal(Can())
  .but {
    FormalIt {
      Be {
        Great()
        ToInfinitive {
          Watch {
            Phone()
            Open {
              A {
                Gift()
              }
              .that(.omitted) { gift in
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
          .purpose {
            See {
              Their {
                Reaction()
              }
            }
          }
        }
      }
    }
    .modal(Can())
    .focus(Also())
  }
