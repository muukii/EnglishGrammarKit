// Phantom types. They never exist at runtime; they only decide what compiles.
// Their names show up in compiler errors, so they are worded to explain the mistake.

// MARK: - Clauses

/// Whether every argument of a clause is filled in.
public protocol Saturation: Sendable {}

/// Every argument is present, so the clause can stand alone as a sentence.
public enum Complete: Saturation {}

/// One argument was handed over to a relative pronoun or a question word.
public protocol Incomplete: Saturation {}

/// The subject is missing: "(who) left the phone".
public enum MissingSubject: Incomplete {}

/// An object is missing, of the verb or of a preposition: "(that) he left", "(that) he left it on".
public enum MissingObject: Incomplete {}

// MARK: - Nominals

/// What a noun still needs, or already has, in front of it.
public protocol NominalForm: Sendable {}

/// Forms that can be a subject or an object.
public protocol ArgumentForm: NominalForm {}

/// Forms that accept adjectives, prepositional phrases and relative clauses. Pronouns don't.
public protocol DescribableForm: NominalForm {}

/// Forms that don't have a determiner yet.
public protocol UndeterminedForm: DescribableForm {}

/// A singular countable noun on its own ("phone"). It needs `a`, `the`, `my`, … before it can be used.
public enum NeedsDeterminer: UndeterminedForm {}

/// A plural noun without a determiner ("phones").
public enum BarePlural: UndeterminedForm, ArgumentForm {}

/// An uncountable noun without a determiner ("water").
public enum Uncountable: UndeterminedForm, ArgumentForm {}

/// A noun that already has its determiner ("the phone").
public enum Determined: DescribableForm, ArgumentForm {}

/// A pronoun or a name. It takes neither determiners nor adjectives.
public enum Standalone: ArgumentForm {}

/// Decides between `who` and `which`.
public protocol ReferentKind: Sendable {}
public enum Human: ReferentKind {}
public enum Nonhuman: ReferentKind {}
