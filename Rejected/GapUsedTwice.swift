// *the phone that left (both ends are the phone)
// expect: Gap
import SentenceKit

let sentence =
  Phone().the().that { phone in Leave(subject: phone, object: phone) }
