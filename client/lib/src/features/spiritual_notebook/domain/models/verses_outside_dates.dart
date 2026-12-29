import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:equatable/equatable.dart';

class VersesOutsideDates extends Equatable {
  final RuleItem item;
  final CairoDay date;
  final bool isAfterEnd;

  @override
  List<Object?> get props => [item, date, isAfterEnd];

  const VersesOutsideDates({
    required this.item,
    required this.date,
    required this.isAfterEnd,
  });
}
