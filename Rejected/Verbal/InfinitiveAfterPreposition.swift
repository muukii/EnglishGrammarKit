// *She talks about to buy a gift.
// expect: 前置詞の後ろに to 不定詞は置けません
import EnglishGrammarKit

let sentence =
  She { Talk() }.about { ToInfinitive { Buy { A { Gift() } } } }
