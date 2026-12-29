// *All he did was treated you
// expect: to 不定詞、動名詞、原形不定詞に時制は付きません
import EnglishGrammarKit

let sentence = All().that(.omitted) { all in He { Do { all } } }.predicate { Be { Treat { You() }.tense(Past()) } }
