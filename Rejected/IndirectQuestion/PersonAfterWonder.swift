// *I wonder him what she bought.
// expect: この2つの組み合わせを取りません
import EnglishGrammarKit

let sentence =
  I { Wonder { He(); What { thing in She { Buy { thing } } }.tense(.past) } }
