// 助動詞の一覧。否定の短縮形も書いています。may と might は、ふつう短縮しません。

/// できる、ありうる: It can be stressful.
public struct Can: Modal {
  public static let _forms = _ModalForms("can", contracted: ("can", "'t"), joinsNot: true)
  public init() {}
}
/// できた、ありうる
public struct Could: Modal {
  public static let _forms = _ModalForms("could", contracted: ("could", "n't"))
  public init() {}
}
/// だろう、するつもりだ
public struct Will: Modal {
  public static let _forms = _ModalForms("will", contracted: ("won", "'t"))
  public init() {}
}
/// だろう（控えめ）
public struct Would: Modal {
  public static let _forms = _ModalForms("would", contracted: ("would", "n't"))
  public init() {}
}
/// かもしれない、してもよい
public struct May: Modal {
  public static let _forms = _ModalForms("may", contracted: nil)
  public init() {}
}
/// かもしれない（控えめ）
public struct Might: Modal {
  public static let _forms = _ModalForms("might", contracted: nil)
  public init() {}
}
/// しなければならない、にちがいない
public struct Must: Modal {
  public static let _forms = _ModalForms("must", contracted: ("must", "n't"))
  public init() {}
}
/// したほうがよい、はずだ
public struct Should: Modal {
  public static let _forms = _ModalForms("should", contracted: ("should", "n't"))
  public init() {}
}
