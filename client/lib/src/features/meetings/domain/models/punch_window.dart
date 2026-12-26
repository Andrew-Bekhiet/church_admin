import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class PunchWindow extends Equatable {
  final TimeOfDay start;
  final TimeOfDay end;

  String get label => 'من ${_inArabic(start)} إلى ${_inArabic(end)}';

  bool get endsAfterItStarts => end.isAfter(start);

  @override
  List<Object?> get props => [start, end];

  const PunchWindow({required this.start, required this.end});

  bool overlaps(PunchWindow other) =>
      start.isBefore(other.end) && other.start.isBefore(end);

  String _inArabic(TimeOfDay time) => DateFormat.jm(
    'ar_EG',
  ).format(DateTime.utc(2024, 1, 1, time.hour, time.minute));
}
