import 'package:collection/collection.dart';

/// Who set a rule.
enum RuleSetByKind {
  program('program'),
  account('account');

  static RuleSetByKind? maybeFromWire(String? wireName) =>
      values.firstWhereOrNull((known) => known.wireName == wireName);

  final String wireName;

  const RuleSetByKind(this.wireName);
}
