import 'package:collection/collection.dart';

/// Why the Core took an encouragement but did not send it.
enum EncouragementSkipReason {
  notLinked('not_linked'),
  outsideAssignment('outside_assignment');

  static EncouragementSkipReason? maybeFromWire(String? wireName) =>
      values.firstWhereOrNull((known) => known.wireName == wireName);

  final String wireName;

  const EncouragementSkipReason(this.wireName);
}
