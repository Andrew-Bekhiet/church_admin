import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_field_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class VersesRefusal extends Equatable {
  static const String _weekdaysField = 'weekdays';
  static const String _insteadGroup = 'instead';

  static final RegExp _itemKey = RegExp(
    '${RuleItem.verseKeyPrefix}[0-9a-f]{8}',
  );

  static final Map<VersesRefusalReason, RegExp> _wordings = {
    VersesRefusalReason.missingVerse: RegExp(r'there is no verse (\d+)'),
    VersesRefusalReason.joinedVerse: RegExp(
      r'verse (\d+) of .* is printed on one line .* choose '
      '(?<$_insteadGroup>\\d+)',
    ),
    VersesRefusalReason.dateBeforeRule: RegExp(
      r'is before the rule, which starts on (\S+)',
    ),
    VersesRefusalReason.startsAfterRule: RegExp(
      r'start after the rule, on (\S+)',
    ),
    VersesRefusalReason.tooManyDates: RegExp('dates in all'),
    VersesRefusalReason.notAllowed: RegExp('is not an item of the program'),
  };

  static VersesRefusal? firstIn(List<CoreFieldError> fields) => fields
      .where((field) => field.field == _weekdaysField)
      .expand((field) => field.problems)
      .map(_of)
      .nonNulls
      .firstOrNull;

  static VersesRefusal? _of(String problem) {
    final key = _itemKey.firstMatch(problem)?.group(0);
    if (key == null) return null;
    final found = _wordings.entries
        .map((wording) => (wording.key, wording.value.firstMatch(problem)))
        .firstWhereOrNull((match) => match.$2 != null);
    final reason = found?.$1 ?? VersesRefusalReason.other;
    final said = found?.$2;
    final date = RegExp('$key ([0-9-]+)').firstMatch(problem)?.group(1);

    return VersesRefusal(
      reason: reason,
      itemKey: key,
      date: CairoDay.tryParseWire(date),
      verse: switch (reason) {
        .missingVerse || .joinedVerse => int.tryParse(said?.group(1) ?? ''),
        _ => null,
      },
      verseInstead: reason == .joinedVerse
          ? int.tryParse(said?.namedGroup(_insteadGroup) ?? '')
          : null,
      ruleStart: switch (reason) {
        .dateBeforeRule ||
        .startsAfterRule => CairoDay.tryParseWire(said?.group(1)),
        _ => null,
      },
    );
  }

  final VersesRefusalReason reason;
  final String itemKey;
  final CairoDay? date;
  final int? verse;
  final int? verseInstead;
  final CairoDay? ruleStart;

  @override
  List<Object?> get props => [
    reason,
    itemKey,
    date,
    verse,
    verseInstead,
    ruleStart,
  ];

  const VersesRefusal({
    required this.reason,
    required this.itemKey,
    this.date,
    this.verse,
    this.verseInstead,
    this.ruleStart,
  });
}

enum VersesRefusalReason {
  missingVerse,
  joinedVerse,
  dateBeforeRule,
  startsAfterRule,
  tooManyDates,
  notAllowed,
  other,
}
