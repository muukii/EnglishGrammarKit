// as soon as possible を、文法の部品から組み立てる例です。
//
// 1つめの as は very と同じ程度の語で、soon にかかります。2つめの as は、比べる節をつなぎます。

#if canImport(Playgrounds)
internal import Playgrounds

#Playground("as quickly as he can") {
  let sentence = He {
    Run()
  }
  .adverb {
    Quickly().degree {
      As {
        He {
          Can()
        }
      }
    }
  }
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

// 書き方1: もとの節をすべて書いてから、it is を省く。
// .subjectAndBe(.omitted) を消すと、as soon as it is possible になります。
#Playground("as soon as (it is) possible") {
  let sentence = She {
    Reply()
  }
  .adverb {
    Soon().degree {
      As {
        FormalIt {
          Be {
            Possible()
            OmittedToInfinitive()
          }
        }
        .subjectAndBe(.omitted)
      }
    }
  }
  .modal(.should)
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

// 書き方2: 残る語だけを書く。型と木は、書き方1と同じ
#Playground("as soon as possible") {
  let sentence = She {
    Reply()
  }
  .adverb {
    Soon().degree {
      As {
        Possible()
      }
    }
  }
  .modal(.should)
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}
#endif
