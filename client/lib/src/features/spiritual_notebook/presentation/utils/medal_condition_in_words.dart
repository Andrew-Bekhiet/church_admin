import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_condition_type_in_words.dart';

extension MedalConditionInWords on MedalCondition {
  /// What earns it, in words; null for a type this app does not know.
  String? earnedByIn(Translations texts) => type?.earnedByIn(texts, atLeast);
}
