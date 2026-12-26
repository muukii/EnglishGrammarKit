// *the phone that did he leave
// expect: Complete
import SentenceKit

let sentence =
  Phone().the().that { phone in Leave(subject: He(), object: phone).question() }
