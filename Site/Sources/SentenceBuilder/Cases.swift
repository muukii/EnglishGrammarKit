import EnglishGrammarKit

/// コンパイラと突き合わせる、1つの文。
public struct Case: Sendable {
  public let query: String
  public let code: String
  public let result: Result<Composed, Rejection>
  /// 間違いが2つ以上あるか。どちらを先に説明するかは、サイトとコンパイラで違うことがあります。
  public let hasOtherMistakes: Bool
}

extension Selection {
  /// 規則が関わる所を、組み合わせで広く通ります。画面で選べる組み合わせの全部ではありません。
  public static func cases() -> [Case] {
    var queries: [String] = Site.examples.map(\.query)
    func ids(_ slot: Slot) -> [String] { slot.choices.map(\.id) }

    // 名詞句: 限定詞 × 数 × 形容詞 × 後ろの説明
    for noun in ["Phone", "Apple", "Water", "It"] {
      for determiner in ids(.determiner) {
        for number in ids(.number) {
          for adjective in [Choices.none, "Old", "Asleep"] {
            for description in ids(.description) {
              queries.append(
                "subject=She&verb=Like&frame=noun&noun=\(noun)&determiner=\(determiner)&number=\(number)&adjective=\(adjective)&description=\(description)")
            }
          }
        }
      }
    }
    // 動詞 × 中に書くもの
    for verb in ids(.verb) {
      for frame in ids(.frame) {
        for noun in ["noun=Phone", "noun=Phone&determiner=A", "noun=Music", "noun=It", "noun=Phone&determiner=The&description=that he left"] {
          queries.append("subject=She&verb=\(verb)&frame=\(frame)&\(noun)&complement=Asleep")
          if !(Choices.frames.first { $0.id == frame }!.value.hasNoun) { break }
        }
      }
      for adverb in ids(.adverb) { queries.append("subject=They&verb=\(verb)&adverb=\(adverb)") }
    }
    // 主語 × 補語の数
    for subject in ids(.subject) {
      for verb in ["Be", "Become"] {
        for noun in ["noun=Teacher&determiner=A", "noun=Teacher&number=複数", "noun=Phone&determiner=A", "noun=Phone&number=複数"] {
          queries.append("subject=\(subject)&verb=\(verb)&frame=noun&\(noun)")
        }
      }
      queries.append("subject=\(subject)&verb=Go&adverb=Home&perfect=perfect&negative=n't")
      for verb in ["Be", "Become", "Like"] { queries.append("subject=\(subject)&verb=\(verb)&frame=action") }
      queries.append("subject=\(subject)&verb=Be&frame=adjective&complement=Great&tense=Past()")
    }
    // 節に付けるもの
    for verb in ["subject=He&verb=Go&adverb=Home", "subject=He&verb=Be&frame=adjective&complement=Busy", "subject=All he did&verb=Be&frame=action"] {
      for perfect in ids(.perfect) {
        for negative in ids(.negative) {
          for question in ids(.question) {
            for tense in ids(.tense) {
              for modal in [Choices.none, "Can", "May"] {
                // 主語も述語も長い文に時制と助動詞を両方付けると、コンパイラが時間切れになり、説明が出ないことがあります。
                // 同じ間違いは、ほかの2つの文で確かめています。
                if verb.contains("frame=action"), tense != Choices.none, modal != Choices.none { continue }
                queries.append(
                  "\(verb)&perfect=\(perfect)&negative=\(negative)&question=\(question)&tense=\(tense)&modal=\(modal)")
              }
            }
          }
        }
      }
    }

    var seen: Set<Selection> = []
    return queries.map(Selection.init(query:)).filter { seen.insert($0).inserted }.map {
      let result = $0.compose()
      var hasOtherMistakes = false
      if case .failure(let rejection) = result {
        // 見つけた間違いを外しても、まだ弾かれるか。
        hasOtherMistakes = $0[rejection.slot] != 0 && $0.with(rejection.slot, 0).rejection() != nil
      }
      return Case(query: $0.query, code: SourceCode($0).text, result: result, hasOtherMistakes: hasOtherMistakes)
    }
  }
}

extension Rejection {
  /// ライブラリの宣言が変わって、説明を引けなくなったもの。
  public static var missingExplanations: [String] { Explanation.all.filter { $0.hasPrefix("??") } }
}
