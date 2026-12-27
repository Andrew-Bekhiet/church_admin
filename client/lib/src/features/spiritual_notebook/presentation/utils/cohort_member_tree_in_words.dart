import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_tree.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';

extension CohortMemberTreeInWords on CohortMemberTree {
  String shapeIn(Translations texts) =>
      NotebookItemCatalog.treeShapeLabel(texts, shape);

  /// How long it has been thirsty on [today], in words («يومين»); null while
  /// it is watered.
  String? thirstyForIn(Translations texts, {required CairoDay today}) {
    final since = thirstySince;
    if (since == null) return null;

    final days = today.daysSince(CairoDay.of(since));
    if (days <= 0) return texts.notebook.day.today;

    return texts.notebookClass.memberTree.thirstyDays(count: days);
  }
}
