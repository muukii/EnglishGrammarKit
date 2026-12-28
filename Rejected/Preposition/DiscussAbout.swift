// *She discussed about the movie.
// expect: about は要りません
import EnglishGrammarKit

let sentence =
  Discuss(subject: She(), object: It()).about(Movie().the())
