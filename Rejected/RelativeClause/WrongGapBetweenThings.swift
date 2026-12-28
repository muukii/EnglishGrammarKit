// *the table that she left the phone that he used on, where he used the table and not the phone
// expect: 外側の名詞の空いた場所を使っています
import EnglishGrammarKit

let sentence =
  Table().the().that { table in
    Leave(subject: She(), object: Phone().the().that { phone in Use(subject: He(), object: table) }).on(table)
  }
