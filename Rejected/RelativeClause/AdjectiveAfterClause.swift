// *the phone that he left old
// expect: 形容詞は、that の節や to 不定詞より先に付けます
import EnglishGrammarKit

let sentence =
  Buy(subject: She(), object: Phone().the().that { He().predicate(Leave(object: $0)) }.old())
