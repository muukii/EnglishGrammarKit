// *the man which left
// expect: Nonhuman
import SentenceKit

let sentence =
  Man().the().which { man in Go(subject: man) }
