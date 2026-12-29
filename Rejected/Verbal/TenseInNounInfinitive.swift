// *a friend to helped me
// expect: 主語や時制、助動詞は付きません
import EnglishGrammarKit

let sentence =
  A { Friend() }.to { friend in friend { Help { I() } }.tense(Past()) }
