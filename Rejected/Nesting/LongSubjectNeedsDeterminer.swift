// *Old phone is great.
// expect: 可算名詞の単数には a / the / my
import EnglishGrammarKit

let sentence = Phone().old().predicate { Be { Great() } }
