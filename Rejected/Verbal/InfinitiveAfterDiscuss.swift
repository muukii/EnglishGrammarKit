// *She discusses to buy gifts.
// expect: discuss の後ろの動詞は、to 不定詞ではなく動名詞にします
import EnglishGrammarKit

let sentence =
  She { Discuss { ToInfinitive { Buy { Gift().plural() } } } }
