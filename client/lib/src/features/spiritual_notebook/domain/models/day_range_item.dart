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

  factory DayRangeItem.fromJson(Map<String, dynamic> json) => DayRangeItem(
    day: json['day']?.toString() ?? '',
    complete: json['complete'] == true,
    marked: json['marked'] == true,
  );
}
