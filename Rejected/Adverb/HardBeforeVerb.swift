// *She hard works.
// expect: 'MannerAdverb'
import EnglishGrammarKit

let sentence =
  She { Work() }.manner(Hard(), at: .beforeVerb)
