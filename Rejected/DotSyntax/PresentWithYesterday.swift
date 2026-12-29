// *She works yesterday.
// expect: yesterday は過去形と一緒に使います
import EnglishGrammarKit

let sentence = She { Work() }.tense(.present(.yesterday))
