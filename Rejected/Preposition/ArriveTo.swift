// *She arrived to the city.
// expect: arrive には to ではなく at か in
import EnglishGrammarKit

let sentence =
  Arrive(subject: She()).to(City().the())
