// *He runs as quickly as she will can
// expect: 助動詞で終わる節に、時制や別の助動詞、完了形、副詞は付けられません
import EnglishGrammarKit

let sentence = He { Run() }.adverb { Quickly().degree { As { She { Can() }.modal(Will()) } } }
