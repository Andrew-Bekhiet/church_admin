import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

part 'cohort_member_tree.freezed.dart';
part 'cohort_member_tree.g.dart';

/// A cohort member's tree as the class list shows it. How thirsty it is comes
/// from the member's `tree_thirst_state`, the Core's own reading, not from
/// `thirst_level`.
@coreModel
@coreFromJson
class CohortMemberTree with _$CohortMemberTree {
  static const String _locale = 'ar_EG';

  /// Null when [json] is not an object, as from a Core older than `tree`.
  static CohortMemberTree? tryFromJson(Object? json) => switch (json) {
    final Map<dynamic, dynamic> object => _$CohortMemberTreeFromJson(object),
    _ => null,
  };

  /// 0 when he has no tree.
  @JsonKey(defaultValue: 0)
  final int stage;

  final String? shape;

  /// When the thirst began: null while watered, kept for a tree that died
  /// of thirst.
  @JsonKey(fromJson: CoreJson.time)
  final DateTime? thirstySince;

  String get shapeLabel => NotebookItemCatalog.treeShapeLabel(shape);

  const CohortMemberTree({
    required this.stage,
    this.shape,
    this.thirstySince,
  });

  /// How long it has been thirsty on [today], in words («يومين»); null while
  /// it is watered.
  String? thirstyForOn(CairoDay today) {
    final since = thirstySince;
    if (since == null) return null;

    final days = today.daysSince(CairoDay.of(since));
    if (days <= 0) return t.notebook.day.today;

    return Intl.plural(
      days,
      one: 'يوم',
      two: 'يومين',
      few: '${days.inArabicDigits} أيام',
      other: '${days.inArabicDigits} يوم',
      locale: _locale,
    );
  }
}
