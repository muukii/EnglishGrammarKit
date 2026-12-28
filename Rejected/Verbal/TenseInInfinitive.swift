// *She went home to slept.
// expect: to 不定詞、動名詞、原形不定詞に時制は付きません
import EnglishGrammarKit

let sentence =
  Go(subject: She()).place(Home()).purpose(Sleep().tense(Past()))
