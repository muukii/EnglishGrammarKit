// *The buying gifts is stressful.
// expect: 動名詞に、冠詞は付きません
import SentenceKit

let sentence =
  Gerund(Buy(object: Gift().plural())).the()
