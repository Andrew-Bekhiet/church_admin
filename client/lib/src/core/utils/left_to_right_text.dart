import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';

/// A phone or a day in Arabic-Indic digits, shown left to right whatever
/// the line around it. The isolate sets it apart from a right-to-left line;
/// the override inside keeps its parts in the order written, which the
/// isolate alone does not: it showed «٢٠٠٨-٠٣-١٦» as «١٦-٠٣-٢٠٠٨».
extension LeftToRightText on String {
  static const String _leftToRightIsolate = '\u2066';
  static const String _leftToRightOverride = '\u202D';
  static const String _popDirectionalFormatting = '\u202C';
  static const String _popDirectionalIsolate = '\u2069';

  /// How the app writes days for people.
  static const String _dayPattern = 'yyyy/M/d';
  static const String _dayLocale = 'ar_EG';

  /// A phone as written («+٢٠١٠…»), its «+» in front.
  String get leftToRightWithArabicDigits =>
      withArabicDigits._setApartLeftToRight;

  /// A day the Core or Church Admin sends («2008-03-16») as [DateFormat]
  /// writes it in `yyyy/M/d`: «٢٠٠٨/٣/١٦», the year on the left. A text that
  /// is not a day stays as written.
  String get leftToRightDate => switch (DateTime.tryParse(this)) {
    final day? => DateFormat(
      _dayPattern,
      _dayLocale,
    ).format(day)._setApartLeftToRight,
    null => leftToRightWithArabicDigits,
  };

  String get _setApartLeftToRight =>
      '$_leftToRightIsolate$_leftToRightOverride$this'
      '$_popDirectionalFormatting$_popDirectionalIsolate';
}
