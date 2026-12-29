import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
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
}
