// *the phone that he left it
// expect: Incomplete
import SentenceKit

let sentence =
  Phone().the().that { _ in Leave(subject: He(), object: It()) }
