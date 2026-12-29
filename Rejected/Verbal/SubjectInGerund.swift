// *She buying gifts is stressful.
// expect: 主語は書きません
import EnglishGrammarKit

let sentence =
  Gerund { She { Buy { Gift().plural() } } }.predicate { Be { Stressful() } }
