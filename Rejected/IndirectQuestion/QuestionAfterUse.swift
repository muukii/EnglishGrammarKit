// *She uses whether he can come.
// expect: 間接疑問文を取る動詞（TakesQuestion）に入っていません
import EnglishGrammarKit

let sentence =
  She { Use { He { Come() }.question().modal(.can) } }
