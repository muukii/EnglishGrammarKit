// *the phone that he left it
// expect: 節に空いた場所がありません
import SentenceKit

let sentence =
  Phone().the().that { _ in Leave(subject: He(), object: It()) }
