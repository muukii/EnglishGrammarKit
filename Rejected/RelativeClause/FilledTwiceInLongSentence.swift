// *… to watch someone open a gift you've bought them it, deep inside a long sentence
// expect: 節に空いた場所がありません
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
            Someone()
            Open {
              A {
                Gift()
              }
              .that(.omitted) { gift in
                You {
                  Buy {
                    TheySingular()
                    It()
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
