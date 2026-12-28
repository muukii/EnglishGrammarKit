// *the phone that did he leave
// expect: 疑問文の語順になりません
import EnglishGrammarKit

let sentence =
  Phone().the().that { phone in Leave(subject: He(), object: phone).question() }
