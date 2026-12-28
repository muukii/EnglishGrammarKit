// *She buying gifts is stressful.
// expect: 主語は書きません
import EnglishGrammarKit

let sentence =
  Be(subject: Gerund(Buy(subject: She(), object: Gift().plural())), complement: Stressful())
