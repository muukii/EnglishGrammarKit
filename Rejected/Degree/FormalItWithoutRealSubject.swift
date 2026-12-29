// *She replies as soon as it is possible, without a place for the real subject
// expect: 形式主語の it には、本当の主語が必要です
import EnglishGrammarKit

let sentence = She { Reply() }.adverb { Soon().degree { As { FormalIt { Be { Possible() } } } } }
