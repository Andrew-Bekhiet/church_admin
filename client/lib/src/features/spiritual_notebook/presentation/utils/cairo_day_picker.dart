import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

abstract final class CairoDayPicker {
  /// How far ahead a day may be picked when nothing ends it sooner.
  static const int _horizonDays = 730;

  static Future<CairoDay?> show(
    BuildContext context, {
    required CairoDay first,
    required CairoDay initial,
    CairoDay? last,
  }) async {
    final end = last ?? first.plusDays(_horizonDays);
    final start = initial.daysSince(first) < 0 ? first : initial;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(start.year, start.month, start.day),
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: DateTime(end.year, end.month, end.day),
    );

    return switch (picked) {
      final picked? => CairoDay(
        year: picked.year,
        month: picked.month,
        day: picked.day,
      ),
      null => null,
    };
  }
}
