import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cohort_member_tree_in_words.dart';

extension CohortSummaryInWords on CohortSummary {
  /// How long [member]'s tree has been thirsty on this summary's [day], in
  /// words; null while watered or when either is unknown.
  String? thirstyForIn(
    Translations texts, {
    required CohortMemberSummary member,
  }) => switch ((member.tree, CairoDay.tryParseWire(day))) {
    (final tree?, final today?) => tree.thirstyForIn(texts, today: today),
    _ => null,
  };
}
