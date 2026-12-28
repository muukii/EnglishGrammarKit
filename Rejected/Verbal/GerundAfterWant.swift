// *She wants buying a gift.
// expect: want の後ろの動詞は、動名詞ではなく to 不定詞にします
import EnglishGrammarKit

let sentence =
  Want(subject: She(), object: Gerund(Buy(object: Gift().a())))
