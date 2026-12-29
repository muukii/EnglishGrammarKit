// *Buy gifts, but she is busy.
// expect: 主語のある文どうしです
import EnglishGrammarKit

let sentence =
  Buy { Gift().plural() }.but { She { Be { Busy() } } }
