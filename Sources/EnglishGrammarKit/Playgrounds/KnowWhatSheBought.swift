// 疑問文を、文の中に入れる例です。
//
// 書くものは同じ疑問文です。中に入ると、did she buy が she bought に戻ります。

#if canImport(Playgrounds)
internal import Playgrounds

#Playground("What did she buy? / I know what she bought.") {
  let question = What { thing in
    She {
      Buy {
        thing
      }
    }
  }
  .tense(.past)

  print(question.render().text)

  let sentence = I {
    Know {
      question
    }
  }
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

// Yes / No で答える疑問文には、whether が付きます
#Playground("She wonders whether he can come") {
  let sentence = She {
    Wonder {
      He {
        Come()
      }
      .question()
      .modal(.can)
    }
  }
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

// 中は同じ she bought ▢ でも、関係代名詞の節は形容詞の働き、間接疑問文は名詞の働きです
#Playground("the phone that she bought / what she bought") {
  let relative = I {
    Like {
      The {
        Phone()
      }
      .that { phone in
        She {
          Buy {
            phone
          }
        }
        .tense(.past)
      }
    }
  }

  let question = She {
    Ask {
      He()
      What { thing in
        She {
          Buy {
            thing
          }
        }
      }
    }
  }
  .tense(.past)

  print(relative.render().text)
  print(question.render().text)
}

// 間違いの例。// を外すと「wonder は自動詞です」「like は間接疑問文を取りません」というエラーになります。
#Playground("wonder the phone, like what she bought") {
  // _ = I {
  //   Wonder {
  //     The {
  //       Phone()
  //     }
  //   }
  // }

  // _ = I {
  //   Like {
  //     What { thing in
  //       She {
  //         Buy {
  //           thing
  //         }
  //       }
  //     }
  //     .tense(.past)
  //   }
  // }
}
#endif
