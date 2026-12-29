// *as soon as possible here, reduced after here was added
// expect: it is を省けるのは、it is possible のように
import EnglishGrammarKit

let sentence = She { Reply() }.adverb { Soon().degree { As { FormalIt { Be { Possible(); OmittedToInfinitive() } }.adverb { Here() }.subjectAndBe(.omitted) } } }
