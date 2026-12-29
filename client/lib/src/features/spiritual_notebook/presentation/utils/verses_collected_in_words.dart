import 'package:church_admin/src/core/l10n/strings.g.dart';

extension VersesCollectedInWords on int {
  String get versesCollectedInWords =>
      t.notebookAnswers.own.versesCollected(count: this);
}
