// 20 verbs: the 19 here, and `Be`, which has its own structure.
//
// Each verb is a word (`GoVerb`) and a clause that uses it (`Go`).

// MARK: - Without an object

public enum GoVerb: IntransitiveVerb { public static let lexeme = VerbLexeme("go", past: "went") }
public typealias Go<S: Saturation> = Intransitive<GoVerb, S>

public enum ComeVerb: IntransitiveVerb { public static let lexeme = VerbLexeme("come", past: "came") }
public typealias Come<S: Saturation> = Intransitive<ComeVerb, S>

public enum SleepVerb: IntransitiveVerb { public static let lexeme = VerbLexeme("sleep", past: "slept") }
public typealias Sleep<S: Saturation> = Intransitive<SleepVerb, S>

public enum ArriveVerb: IntransitiveVerb { public static let lexeme = VerbLexeme("arrive") }
public typealias Arrive<S: Saturation> = Intransitive<ArriveVerb, S>

public enum WorkVerb: IntransitiveVerb { public static let lexeme = VerbLexeme("work") }
public typealias Work<S: Saturation> = Intransitive<WorkVerb, S>

public enum ReplyVerb: IntransitiveVerb { public static let lexeme = VerbLexeme("reply") }
public typealias Reply<S: Saturation> = Intransitive<ReplyVerb, S>

// MARK: - With an object

public enum PickUpVerb: TransitiveVerb { public static let lexeme = VerbLexeme("pick", particle: "up") }
public typealias PickUp<S: Saturation> = Transitive<PickUpVerb, S>

public enum LeaveVerb: TransitiveVerb { public static let lexeme = VerbLexeme("leave", past: "left") }
public typealias Leave<S: Saturation> = Transitive<LeaveVerb, S>

public enum SeeVerb: TransitiveVerb { public static let lexeme = VerbLexeme("see", past: "saw") }
public typealias See<S: Saturation> = Transitive<SeeVerb, S>

public enum BuyVerb: TransitiveVerb { public static let lexeme = VerbLexeme("buy", past: "bought") }
public typealias Buy<S: Saturation> = Transitive<BuyVerb, S>

public enum MakeVerb: TransitiveVerb { public static let lexeme = VerbLexeme("make", past: "made") }
public typealias Make<S: Saturation> = Transitive<MakeVerb, S>

public enum GiveVerb: TransitiveVerb { public static let lexeme = VerbLexeme("give", past: "gave") }
public typealias Give<S: Saturation> = Transitive<GiveVerb, S>

public enum LikeVerb: TransitiveVerb { public static let lexeme = VerbLexeme("like") }
public typealias Like<S: Saturation> = Transitive<LikeVerb, S>

public enum UseVerb: TransitiveVerb { public static let lexeme = VerbLexeme("use") }
public typealias Use<S: Saturation> = Transitive<UseVerb, S>

public enum WatchVerb: TransitiveVerb { public static let lexeme = VerbLexeme("watch") }
public typealias Watch<S: Saturation> = Transitive<WatchVerb, S>

// MARK: - With an object that can be left unsaid

public enum ReadVerb: OptionalObjectVerb { public static let lexeme = VerbLexeme("read", past: "read") }
public typealias Read<S: Saturation> = Transitive<ReadVerb, S>

public enum WriteVerb: OptionalObjectVerb { public static let lexeme = VerbLexeme("write", past: "wrote") }
public typealias Write<S: Saturation> = Transitive<WriteVerb, S>

public enum EatVerb: OptionalObjectVerb { public static let lexeme = VerbLexeme("eat", past: "ate") }
public typealias Eat<S: Saturation> = Transitive<EatVerb, S>

public enum StudyVerb: OptionalObjectVerb { public static let lexeme = VerbLexeme("study") }
public typealias Study<S: Saturation> = Transitive<StudyVerb, S>
