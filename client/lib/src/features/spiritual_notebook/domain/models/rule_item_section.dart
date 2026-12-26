import 'package:church_admin/church_admin.dart';

/// The parts a rule is drawn in, in this order. An item of a kind this
/// version does not know still has one, so it is never left out.
enum RuleItemSection {
  prayers('الصلوات'),
  numbers('أرقام'),
  questions('أسئلة'),
  others('باقي القانون');

  static const String _prayerKeyPrefix = 'prayer_';

  final String label;

  const RuleItemSection(this.label);

  static RuleItemSection of(String key, {required bool isCheck}) {
    if (key.startsWith(RuleItem.questionKeyPrefix)) return questions;
    if (!isCheck || key.startsWith(RuleItem.readingKeyPrefix)) return numbers;
    if (key.startsWith(_prayerKeyPrefix)) return prayers;

    return others;
  }
}
