// *She worked works.
// expect: 時制は1つの節に1回だけ付けます
import EnglishGrammarKit

let sentence = She { Work() }.tense(.past).tense(.present)
