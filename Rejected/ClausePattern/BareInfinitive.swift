// *She used him open the box.
// expect: 'TakesBareInfinitive'
import EnglishGrammarKit

let sentence =
  Use(subject: She(), object: He(), complement: Open(object: Box().the()))
