// *Can she go, but he is busy.
// expect: 疑問文の後ろに文はつなげません
import EnglishGrammarKit

let sentence =
  Go(subject: She()).question().but(Be(subject: He(), complement: Busy()))
