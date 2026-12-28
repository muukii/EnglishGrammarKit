// *the phone who he left
// expect: who は人に使います
import SentenceKit

let sentence =
  Phone().the().who { phone in Leave(subject: He(), object: phone) }
