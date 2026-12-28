// *She uses buying gifts.
// expect: この動詞は、動名詞を目的語に取りません
import EnglishGrammarKit

let sentence =
  Use(subject: She(), object: Gerund(Buy(object: Gift().plural())))
