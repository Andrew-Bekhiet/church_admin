import 'package:collection/collection.dart';

/// What a medal rewards (medal_def's `category`), in the order «أوسمتي»
/// lists them.
enum MedalCategory {
  streak('streak', 'الثبات'),
  completeDays('complete_days', 'الأيام الكاملة'),
  tree('tree', 'الشجرة'),
  fruits('fruits', 'الثمر'),
  level('level', 'المستوى'),

  /// A category the Core added after this app: its medals still show.
  other('', 'أوسمة تانية');

  /// The category of [raw], or [other] for one this app does not know.
  static MedalCategory fromWire(String? raw) =>
      values.firstWhereOrNull(
        (category) => category != other && category.wireName == raw,
      ) ??
      other;

  final String wireName;
  final String label;

  const MedalCategory(this.wireName, this.label);
}
