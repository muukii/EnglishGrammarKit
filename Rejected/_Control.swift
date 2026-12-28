// Has to compile. Without it, a broken setup would look like a success.
import EnglishGrammarKit

let sentence =
  Buy(subject: She(), object: Phone().the().that { phone in Leave(subject: He(), object: phone) })
