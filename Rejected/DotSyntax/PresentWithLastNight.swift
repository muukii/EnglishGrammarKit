// *She works last night.
// expect: last が付いた時は、過去形と一緒に使います
import EnglishGrammarKit

let sentence = She { Work() }.tense(.present { Last { Night() } })
