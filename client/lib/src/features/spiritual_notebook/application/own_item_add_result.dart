import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';

sealed class OwnItemAddResult {
  const OwnItemAddResult();
}

final class OwnItemAdded extends OwnItemAddResult {
  const OwnItemAdded();
}

final class OwnItemDayFull extends OwnItemAddResult {
  final CoreWeekday weekday;

  const OwnItemDayFull(this.weekday);
}

/// The items are not there to take it: not read, being saved or closed.
final class OwnItemNotTaken extends OwnItemAddResult {
  const OwnItemNotTaken();
}
