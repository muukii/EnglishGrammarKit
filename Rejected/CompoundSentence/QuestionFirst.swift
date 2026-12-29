// *Can she go, but he is busy.
// expect: 疑問文の後ろに文はつなげません
import EnglishGrammarKit

let sentence =
  She { Go() }.question().but { He { Be { Busy() } } }
