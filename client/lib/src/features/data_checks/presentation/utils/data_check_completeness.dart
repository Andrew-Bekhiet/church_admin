import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_checks/domain/models/data_check.dart';

extension DataCheckCompleteness on DataCheck {
  String completenessIn(Translations texts) => isComplete
      ? texts.dataChecks.dataCheckFields.isComplete
      : texts.dataChecks.completeness.incomplete(percent: completenessPercent);
}
