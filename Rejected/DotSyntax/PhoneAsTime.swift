// *She worked phones.
// expect: 時を表す語句ではありません
import EnglishGrammarKit

let sentence = She { Work() }.tense(.past { Phone().plural() })
