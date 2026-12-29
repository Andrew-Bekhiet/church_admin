import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:equatable/equatable.dart';

class DatedVersesWindow extends Equatable {
  static const int maxDates = 31;

  static const CairoDay _latest = CairoDay(year: 2099, month: 12, day: 31);

  final CairoDay first;
  final CairoDay last;

  bool get isEmpty => last.daysSince(first) < 0;

  @override
  List<Object?> get props => [first, last];

  const DatedVersesWindow({required this.first, required this.last});

  factory DatedVersesWindow.of({
    required CairoDay today,
    required CairoDay startsOn,
    CairoDay? endsOn,
  }) => DatedVersesWindow(
    first: startsOn.daysSince(today) > 0 ? startsOn : today,
    last: switch (endsOn) {
      final end? when _latest.daysSince(end) > 0 => end,
      _ => _latest,
    },
  );

  CairoDay clamp(CairoDay day) {
    if (day.daysSince(first) < 0) return first;

    return day.daysSince(last) > 0 ? last : day;
  }
}
