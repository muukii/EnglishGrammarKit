// *She used him open the box.
// expect: 'TakesBareInfinitive'
import SentenceKit

let sentence =
  Use(subject: She(), object: He(), complement: Open(object: Box().the()))
