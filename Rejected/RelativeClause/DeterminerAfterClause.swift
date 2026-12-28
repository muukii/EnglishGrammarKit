// *phones that he left the
// expect: 限定詞は、that の節や to 不定詞より先に付けます
import EnglishGrammarKit

let sentence =
  Buy(subject: She(), object: Phone().plural().that { He().predicate(Leave(object: $0)) }.the())
