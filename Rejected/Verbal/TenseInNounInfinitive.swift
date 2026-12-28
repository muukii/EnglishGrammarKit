// *a friend to helped me
// expect: 主語や時制、助動詞は付きません
import EnglishGrammarKit

let sentence =
  Friend().a().to { Help(subject: $0, object: I()).tense(Past()) }
