extension MonthDayKey on DateTime {
  static const fieldWidth = 2;

  String get monthDayKey =>
      '${month.toString().padLeft(fieldWidth, '0')}-'
      '${day.toString().padLeft(fieldWidth, '0')}';
}
