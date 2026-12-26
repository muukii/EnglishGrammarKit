// *the phone who he left
// expect: Human
import SentenceKit

let sentence =
  Phone().the().who { phone in Leave(subject: He(), object: phone) }
