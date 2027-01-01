// *I wonder he can come.
// expect: 動詞の中に入れられる節は、疑問文だけです
import EnglishGrammarKit

let sentence =
  I { Wonder { He { Come() }.modal(.can) } }
