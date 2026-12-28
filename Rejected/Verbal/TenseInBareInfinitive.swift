// *She watched him opened it.
// expect: to 不定詞、動名詞、原形不定詞に時制は付きません
import EnglishGrammarKit

let sentence =
  Watch(subject: She(), object: He(), complement: Open(object: It()).tense(Past()))
