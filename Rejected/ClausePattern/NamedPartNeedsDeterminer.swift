// *She made him teacher.
// expect: 可算名詞の単数には a / the / my などが必要です
import EnglishGrammarKit

let sentence =
  She { Make(object: .he, complement: Teacher()) }
