// *The buying gifts is stressful.
// expect: 動名詞に、冠詞は付きません
import EnglishGrammarKit

let sentence =
  Gerund(Buy(object: Gift().plural())).the()
