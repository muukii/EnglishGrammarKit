// *She discussed about the movie.
// expect: about は要りません
import EnglishGrammarKit

let sentence =
  She { Discuss { It() } }.about { The { Movie() } }
