import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:material_ui/material_ui.dart';

abstract final class CairoDayPicker {
  // How far ahead a day may be picked when nothing ends it sooner.
  static const int _horizonDays = 730;

  static Future<CairoDay?> show(
    BuildContext context, {
    required CairoDay first,
    required CairoDay initial,
    CairoDay? last,
  }) async {
    final start = initial.daysSince(first) < 0 ? first : initial;
    final horizon = first.plusDays(_horizonDays);
    // A day already chosen may lie past it, and the calendar must hold it.
    final end = last ?? (start.daysSince(horizon) > 0 ? start : horizon);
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
