// *Phone is old.
// expect: 可算名詞の単数には a / the / my などが必要です
import EnglishGrammarKit

let sentence =
  Phone().predicate(Be(complement: Old()))
