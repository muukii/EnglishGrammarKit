// *as soon as possible here, with here added to the reduced clause
// expect: it is を省いた節に、副詞などは付けられません
import EnglishGrammarKit

let sentence = She { Reply() }.adverb { Soon().degree { As { FormalIt { Be { Possible(); OmittedToInfinitive() } }.subjectAndBe(.omitted).adverb { Here() } } } }
