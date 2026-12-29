// *the phone that I saw the man that he left
// expect: 外側の名詞
import EnglishGrammarKit

let sentence =
  The { Phone() }.that { phone in
    The { Man() }.that { _ in He { Leave { phone } } }.predicate { See { phone } }
  }
