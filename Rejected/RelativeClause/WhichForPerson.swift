// *the man which left
// expect: which は物に使います
import EnglishGrammarKit

let sentence =
  Man().the().which { man in Leave(subject: man) }
