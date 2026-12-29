// *She left the night
// expect: the が付いた名詞句は、そのままでは時を表す副詞の働きをしません
import EnglishGrammarKit

let sentence = She { Leave() }.tense(Past { The { Night() } })
