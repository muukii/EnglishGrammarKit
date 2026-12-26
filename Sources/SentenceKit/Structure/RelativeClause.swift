/// The empty place that a relative pronoun or a question word leaves behind.
///
/// It isn't a `Nominal`, so it can't be decorated. It can only fill one argument of a clause,
/// and doing that turns the clause into an `Incomplete` one.
public struct Gap<Referent: ReferentKind>: Sendable {
  init() {}
}

/// Marks a relative pronoun that isn't spoken.
public enum OmittedPronoun: Sendable { case omitted }

extension Nominal where Form: DescribableForm {

  /// "the phone **that** he left"
  ///
  /// The closure receives this noun as a gap. The clause has to use it exactly once, or it doesn't compile.
  public func that<C: Clause>(_ clause: (Gap<Referent>) -> C) -> some Nominal<Form, Referent>
  where C.Saturation: Incomplete {
    relative(pronoun: "that", clause(Gap()))
  }

  /// "the phone he left"
  ///
  /// Only possible when an object is missing. "the man left the phone" isn't a relative clause.
  public func that<C: Clause>(_: OmittedPronoun, _ clause: (Gap<Referent>) -> C) -> some Nominal<Form, Referent>
  where C.Saturation == MissingObject {
    relative(pronoun: nil, clause(Gap()))
  }

  private func relative(pronoun: String?, _ clause: some Clause) -> some Nominal<Form, Referent> {
    attaching(Form.self) { nominal, environment in
      let inner = environment.relativeClause(antecedent: nominal.agreement)
      nominal.relativeClauses.append(
        ResolvedRelativeClause(pronoun: pronoun, clause: clause._resolve(in: inner))
      )
    }
  }
}

extension Nominal where Form: DescribableForm, Referent == Human {
  /// "the man **who** left"
  public func who<C: Clause>(_ clause: (Gap<Human>) -> C) -> some Nominal<Form, Human>
  where C.Saturation: Incomplete {
    relative(pronoun: "who", clause(Gap()))
  }
}

extension Nominal where Form: DescribableForm, Referent == Nonhuman {
  /// "the phone **which** he left"
  public func which<C: Clause>(_ clause: (Gap<Nonhuman>) -> C) -> some Nominal<Form, Nonhuman>
  where C.Saturation: Incomplete {
    relative(pronoun: "which", clause(Gap()))
  }
}
