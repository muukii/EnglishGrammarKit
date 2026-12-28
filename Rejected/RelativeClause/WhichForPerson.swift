// *the man which left
// expect: which は物に使います
import SentenceKit

let sentence =
  Man().the().which { man in Leave(subject: man) }
