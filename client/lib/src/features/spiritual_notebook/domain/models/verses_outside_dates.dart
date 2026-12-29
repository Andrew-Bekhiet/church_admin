import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:equatable/equatable.dart';

class VersesOutsideDates extends Equatable {
  final String itemName;
  final CairoDay date;
  final bool isAfterEnd;

  @override
  List<Object?> get props => [itemName, date, isAfterEnd];

  const VersesOutsideDates({
    required this.itemName,
    required this.date,
    required this.isAfterEnd,
  });

  /// Only a new rule's first day is the rule's own; elsewhere it is the day
  /// the change starts.
  String inWordsFrom(CairoDay today, {required bool isNewRule}) {
    final (bound, change) = switch ((isAfterEnd, isNewRule)) {
      (true, _) => ('بعد آخر يوم في القانون', 'آخر يوم'),
      (false, true) => ('قبل أول يوم في القانون', 'أول يوم'),
      (false, false) => ('قبل اليوم اللي التعديل بيبدأ منه', 'يوم البداية'),
    };

    return '$itemName: يوم ${date.dayInWordsFrom(today)} $bound. '
        'غيّر تاريخه أو شيله، أو غيّر $change.';
  }
}
