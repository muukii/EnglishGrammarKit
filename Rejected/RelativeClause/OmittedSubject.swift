// *The man left is busy.
// expect: 主格の関係代名詞は省略できません
import EnglishGrammarKit

let sentence =
  The { Man() }.that(.omitted) { man in man { Leave() } }
