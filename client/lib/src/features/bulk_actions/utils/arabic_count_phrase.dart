import 'package:church_admin/church_admin.dart';

extension ArabicCountPhrase on int {
  static const int _largestCountTakingPlural = 10;

  String phrasedWith({
    required String one,
    required String two,
    required String plural,
    required String singularAccusative,
  }) => switch (this) {
    1 => one,
    2 => two,
    <= _largestCountTakingPlural => '$inArabicDigits $plural',
    _ => '$inArabicDigits $singularAccusative',
  };
}
