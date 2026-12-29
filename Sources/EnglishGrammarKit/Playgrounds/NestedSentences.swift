// 文の構造を、入れ子で書く例です。
//
// { } の中は、その語が必要とする部品です。ドットは、外せる修飾語と、時制や否定です。
// Xcodeのcanvasで動きます。例はタブで切り替えられます。

#if canImport(Playgrounds)
internal import Playgrounds

#Playground("the old phone that he left") {
  let sentence = She {
    PickUp {
      The {
        Phone().old()
      }
      .that { phone in
        He {
          Leave {
            phone
          }
        }
        .tense(.past)
        .on {
          The {
            Table()
          }
        }
      }
    }
  }
  .tense(.past)
  .manner(.quickly)
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}

#Playground("Buying gifts can be stressful, but …") {
  let sentence = Gerund {
    Buy {
      Gift().plural()
    }
  }
  .predicate {
    Be {
      Stressful()
    }
  }
  .modal(.can)
  .but {
    FormalIt {
      Be {
        Great()
        ToInfinitive {
          Watch {
            Someone()
            Open {
              A {
                Gift()
              }
              .that(.omitted) { gift in
                You {
                  Buy {
                    TheySingular()
                    gift
                  }
                }
                .perfect(.contracted)
              }
            }
          }
          .purpose {
            See {
              Their {
                Reaction()
              }
            }
          }
        }
      }
    }
    .modal(.can)
    .focus(.also)
  }
  .render()

  print(sentence.text)
  print(sentence.tree.treeDescription)
}
#endif
