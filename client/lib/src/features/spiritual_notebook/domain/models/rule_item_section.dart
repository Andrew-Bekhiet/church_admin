/// The parts a rule is drawn in, in this order. An item of a kind this
/// version does not know still has one, so it is never left out.
enum RuleItemSection {
  prayers('الصلوات'),
  numbers('أرقام'),
  questions('أسئلة'),
  others('باقي القانون');

  final String label;

  const RuleItemSection(this.label);
}
