// *The man left is busy.
// expect: 主格の関係代名詞は省略できません
import EnglishGrammarKit

let sentence =
  Man().the().that(.omitted) { man in Leave(subject: man) }
