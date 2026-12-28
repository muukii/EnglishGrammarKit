// *She used him open the box.
// expect: 動詞の原形は続けられません
import EnglishGrammarKit

let sentence =
  Use(subject: She(), object: He(), complement: Open(object: Box().the()))
