// All he has done was treat you to a coffee. を、文法の部品から組み立てる例です。
//
// He has done ▢ の ▢ が all で、その中身を be の後ろで言います。骨組みは SVC です。

#if canImport(Playgrounds)
internal import Playgrounds

#Playground("All he has done was treat you to a coffee") {
  let sentence = All().that(.omitted) { all in
    He {
      Do {
        all
      }
    }
    .perfect()
    .tense(.present)
  }
  .predicate {
    Be {
      Treat {
        You()
      }
      .to {
        A {
          Coffee().serving()
        }
      }
    }
  }
  .tense(.past)
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

// to を付けた形。この補語は名詞の働きをするので、主語に do がなくても書けます
#Playground("All he did was to treat you") {
  let sentence = All().that(.omitted) { all in
    He {
      Do {
        all
      }
    }
    .tense(.past)
  }
  .predicate {
    Be {
      ToInfinitive {
        Treat {
          You()
        }
      }
    }
  }
  .tense(.past)
  .render()

  print(sentence.text)
}

// 間違いの例。// を外すと「主語の中に do があるときだけです」というエラーになります。
#Playground("without do") {
  // _ = She {
  //   Be {
  //     Treat {
  //       You()
  //     }
  //   }
  // }

  // _ = All().that(.omitted) { all in
  //   He {
  //     Like {
  //       all
  //     }
  //   }
  // }
  // .predicate {
  //   Be {
  //     Treat {
  //       You()
  //     }
  //   }
  // }
}
#endif
