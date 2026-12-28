// A tense belongs to the clause, not to the verb phrase inside it
// expect: 時制は、主語のある節に付けます
import EnglishGrammarKit

let sentence = She { Buy { It() }.tense(Past()) }
