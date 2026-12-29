// *She made them (several people) a teacher.
// expect: 目的語と数をそろえます
import EnglishGrammarKit

let sentence =
  She { Make(object: .they, complement: A { Teacher() }) }
