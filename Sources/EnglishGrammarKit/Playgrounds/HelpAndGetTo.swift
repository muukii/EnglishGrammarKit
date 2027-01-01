// help の後ろの原形と、get to の2つの to の例です。

#if canImport(Playgrounds)
internal import Playgrounds

// help の後ろには、to のない動詞を続けられます
#Playground("She helped carry the box / She helped him carry the box") {
  let box = The {
    Box()
  }

  let alone = She {
    Help {
      Carry {
        box
      }
    }
  }
  .tense(.past)

  // him は、help の目的語で、carry する人です
  let together = She {
    Help {
      He()
      Carry {
        box
      }
    }
  }
  .tense(.past)

  print(alone.render().text)
  print(together.render().text)
  print(together.render().tree.treeDescription)
}

// 不定詞の to は動詞の原形を、前置詞の to は動名詞を取ります
#Playground("We got to talk / We got to talking") {
  // 話す機会があった
  let chance = We {
    Get {
      ToInfinitive {
        Talk()
      }
    }
  }
  .tense(.past)

  // 話し始めた
  let start = We {
    Get {
      To {
        Gerund {
          Talk()
        }
      }
    }
  }
  .tense(.past)

  print(chance.render().text)
  print(chance.render().tree.treeDescription)
  print(start.render().text)
  print(start.render().tree.treeDescription)
}

// look forward to の to も前置詞です
#Playground("She looks forward to seeing him") {
  let sentence = She {
    LookForward {
      To {
        Gerund {
          See {
            He()
          }
        }
      }
    }
  }

  print(sentence.render().text)
}

// 間違いの例。// を外すと「動詞の原形は続けられません」「look forward to の to は前置詞です」というエラーになります。
#Playground("want go, look forward to see") {
  // _ = She {
  //   Want {
  //     Go()
  //   }
  // }

  // _ = She {
  //   LookForward {
  //     ToInfinitive {
  //       See {
  //         He()
  //       }
  //     }
  //   }
  // }
}
#endif
