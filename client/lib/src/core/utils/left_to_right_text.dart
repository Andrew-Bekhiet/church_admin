import 'package:church_admin/church_admin.dart';

/// A phone or a day in Arabic-Indic digits, shown left to right whatever
/// the line around it. The isolate sets it apart from a right-to-left line;
/// the override inside keeps its parts in the order written, which the
/// isolate alone does not: it showed «٢٠٠٨-٠٣-١٦» as «١٦-٠٣-٢٠٠٨».
extension LeftToRightText on String {
  static const String _leftToRightIsolate = '\u2066';
  static const String _leftToRightOverride = '\u202D';
  static const String _popDirectionalFormatting = '\u202C';
  static const String _popDirectionalIsolate = '\u2069';

  /// A phone as written («+٢٠١٠…»), its «+» in front.
  String get leftToRightWithArabicDigits =>
      '$_leftToRightIsolate$_leftToRightOverride$withArabicDigits'
      '$_popDirectionalFormatting$_popDirectionalIsolate';

  /// A day the Core or Church Admin sends («2008-03-16») as the app writes
  /// days for people, `yyyy/M/d`: «٢٠٠٨/٣/١٦», the year on the left. A text
  /// that is not a day stays as written.
  String get leftToRightDate => switch (DateTime.tryParse(this)) {
    final day? =>
      '${day.year}/${day.month}/${day.day}'.leftToRightWithArabicDigits,
    null => leftToRightWithArabicDigits,
  };
}
