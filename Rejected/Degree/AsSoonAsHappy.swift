// *She replies as soon as happy
// expect: it is を省いて形容詞だけを残せるのは
import EnglishGrammarKit

let sentence = She { Reply() }.adverb { Soon().degree { As { Happy() } } }
