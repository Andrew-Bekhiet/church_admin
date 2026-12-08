import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class DayRangeItem extends Equatable {
  final String day;
  final bool complete;
  final bool marked;

  @override
  List<Object?> get props => [day, complete, marked];

  const DayRangeItem({
    required this.day,
    required this.complete,
    required this.marked,
  });

  /// [view]'s day as the week strip shows it: complete as the Core says,
  /// marked once any of its items holds a value.
  DayRangeItem.of(DayView view)
    : this(
        day: view.day,
        complete: view.complete,
        marked: view.items.any((item) => item.value > 0),
      );

  factory DayRangeItem.fromJson(Map<String, dynamic> json) => DayRangeItem(
    day: json['day']?.toString() ?? '',
    complete: json['complete'] == true,
    marked: json['marked'] == true,
  );
}
