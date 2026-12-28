// *a book to she read
// expect: 名詞にかかる to 不定詞に、主語や時制、助動詞は付きません
import EnglishGrammarKit

let sentence =
  Book().a().to { Read(subject: She(), object: $0) }
