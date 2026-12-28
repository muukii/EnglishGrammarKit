// *the phone that he left on the table, where on the table describes the phone
// expect: 名詞にかかる前置詞句は、that の節や to 不定詞より先に付けます
import EnglishGrammarKit

let sentence =
  Buy(subject: She(), object: Phone().the().that { He().predicate(Leave(object: $0)) }.on(Table().the()))
