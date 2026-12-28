// *the phone that left (both are the phone)
// expect: 1つの節に1つだけです
import EnglishGrammarKit

let sentence =
  Phone().the().that { phone in Leave(subject: phone, object: phone) }
