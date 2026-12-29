// *the table that she left the phone that he used on, where he used the table and not the phone
// expect: 外側の名詞の空いた場所を使っています
import EnglishGrammarKit

let sentence =
  The { Table() }.that { table in
    She { Leave { The { Phone() }.that { phone in He { Use { table } } } } }.on { table }
  }
