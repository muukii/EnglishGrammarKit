// *I like the man left the phone.
// expect: MissingObject
import SentenceKit

let sentence =
  Man().the().that(.omitted) { man in Leave(subject: man, object: Phone().the()) }
