// *She watched him have opened the box.
// expect: 知覚動詞や使役動詞の補語は、完了形にしません
import EnglishGrammarKit

let sentence =
  She { Watch { He(); Open { The { Box() } }.perfect() } }
