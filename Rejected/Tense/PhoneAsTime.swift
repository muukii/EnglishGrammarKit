// *She works every phone
// expect: 時を表す語句ではありません
import EnglishGrammarKit

let sentence = She { Work() }.tense(Present { Every { Phone() } })
