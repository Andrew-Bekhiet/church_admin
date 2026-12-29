import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class SplitChoice extends Equatable {
  final String book;
  final int chapter;
  final int perDay;
  final String startDate;
  final Set<CoreWeekday> weekdays;

  @override
  List<Object?> get props => [book, chapter, perDay, startDate, weekdays];

  const SplitChoice({
    required this.book,
    required this.chapter,
    required this.perDay,
    required this.startDate,
    required this.weekdays,
  });
}
