// *She left night
// expect: 時を表す名詞には、last や every などの限定詞が必要です
import EnglishGrammarKit

let sentence = She { Leave() }.tense(Past { Night() })
