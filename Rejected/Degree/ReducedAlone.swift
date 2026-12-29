// *Possible.
// expect: 省いた部分が何か分からない
import EnglishGrammarKit

let sentence = FormalIt { Be { Possible(); OmittedToInfinitive() } }.subjectAndBe(.omitted).render()
