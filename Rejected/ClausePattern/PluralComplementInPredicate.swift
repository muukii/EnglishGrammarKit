// *She is teachers.
// expect: 主語の人が単数なら
import EnglishGrammarKit

let sentence =
  She().predicate(Be { Teacher().plural() })
