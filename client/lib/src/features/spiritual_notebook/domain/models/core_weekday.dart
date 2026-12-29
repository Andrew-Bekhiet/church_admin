import 'package:collection/collection.dart';

/// A rule's weekday, Sunday first, with the number the Core gives it.
enum CoreWeekday {
  sunday(0, label: 'الأحد', shortLabel: 'أحد'),
  monday(1, label: 'الإثنين', shortLabel: 'اتنين'),
  tuesday(2, label: 'الثلاثاء', shortLabel: 'تلات'),
  wednesday(3, label: 'الأربعاء', shortLabel: 'أربع'),
  thursday(4, label: 'الخميس', shortLabel: 'خميس'),
  friday(5, label: 'الجمعة', shortLabel: 'جمعة'),
  saturday(6, label: 'السبت', shortLabel: 'سبت');

  static CoreWeekday? tryParse(int number) =>
      values.firstWhereOrNull((weekday) => weekday.number == number);

  final int number;
  final String label;
  final String shortLabel;

  const CoreWeekday(
    this.number, {
    required this.label,
    required this.shortLabel,
  });
}
