// *She left last morning
// expect: last morning とは言いません
import EnglishGrammarKit

let sentence = She { Leave() }.tense(Past { Last { Morning() } })
