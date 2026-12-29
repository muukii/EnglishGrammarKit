// *… to watch someone open a gift you've bought them it, deep inside a long sentence
// expect: 節に空いた場所がありません
import EnglishGrammarKit

// The compiler has to find the reason before it gives up on a sentence of this length.
let sentence =
  Gerund { Buy { Gift().plural() } }.predicate(Be { Stressful() })
  .modal(Can())
  .but(
    FormalIt().predicate(
      Be {
        Great()
        ToInfinitive {
          Watch {
            Someone()
            Open {
              Gift().a().that(.omitted) { gift in
                You().predicate(
                  Buy {
                    TheySingular()
                    It()
                  }
                )
                .perfect(.contracted)
              }
            }
          }
          .purpose(See { Reaction().their() })
        }
      }
    )
    .modal(Can())
    .focus(Also())
  )
