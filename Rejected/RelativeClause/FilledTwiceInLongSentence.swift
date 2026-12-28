// *… to watch someone open a gift you've bought them it, deep inside a long sentence
// expect: 節に空いた場所がありません
import EnglishGrammarKit

// The compiler has to find the reason before it gives up on a sentence of this length.
let sentence =
  Gerund(Buy(object: Gift().plural())).predicate(Be(complement: Stressful()))
    .modal(Can())
    .but(
      FormalIt().predicate(
        Be(
          complement: Great(),
          to: Watch(
            object: Someone(),
            complement: Open(
              object: Gift().a().that(.omitted) { gift in
                You().predicate(Buy(indirectObject: TheySingular(), directObject: It())).perfect(.contracted)
              }
            )
          )
          .purpose(See(object: Reaction().their()))
        )
      )
      .modal(Can())
      .focus(Also())
    )
