import 'package:church_admin/church_admin.dart';

enum OwnAnswersFilter {
  all('الكل'),
  verses('آياتي'),
  messages('رسايل ربنا ليّا');

  final String label;

  const OwnAnswersFilter(this.label);

  bool includes(OwnAnswer answer) => switch (this) {
    all => true,
    verses => answer.verse != null,
    messages => answer.itemKey == RuleItem.messageToMeQuestionKey,
  };
}
