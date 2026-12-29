// *She left last day
// expect: last day とは言いません
import EnglishGrammarKit

let sentence = She { Leave() }.tense(Past { Last { Day() } })
