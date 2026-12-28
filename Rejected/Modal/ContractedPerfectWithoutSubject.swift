// *having bought it, with a contracted have
// expect: 短縮形の 've や 's は主語に付きます
import EnglishGrammarKit

let sentence =
  You().predicate(Buy(object: Gift().a()).perfect(.contracted))
