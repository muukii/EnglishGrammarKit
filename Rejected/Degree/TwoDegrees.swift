// *He runs very as quickly
// expect: 程度の語は1つだけです
import EnglishGrammarKit

let sentence = He { Run() }.adverb { Quickly().degree { As() }.degree { Very() } }
