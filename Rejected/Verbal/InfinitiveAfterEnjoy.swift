// *She enjoys to buy gifts.
// expect: enjoy の後ろの動詞は、to 不定詞ではなく動名詞にします
import EnglishGrammarKit

let sentence =
  Enjoy(subject: She(), object: ToInfinitive(Buy(object: Gift().plural())))
