import 'package:collection/collection.dart';

/// A rule's weekday, Sunday first, with the number the Core gives it.
enum CoreWeekday {
  sunday(0),
  monday(1),
  tuesday(2),
  wednesday(3),
  thursday(4),
  friday(5),
  saturday(6);

  static CoreWeekday? tryParse(int number) =>
      values.firstWhereOrNull((weekday) => weekday.number == number);

  final int number;

  const CoreWeekday(this.number);
}
