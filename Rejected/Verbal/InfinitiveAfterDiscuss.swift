// *She discusses to buy gifts.
// expect: discuss の後ろの動詞は、to 不定詞ではなく動名詞にします
import EnglishGrammarKit

let sentence =
  Discuss(subject: She(), object: ToInfinitive(Buy(object: Gift().plural())))
