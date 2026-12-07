import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

/// A cohort member's tree as the class list shows it. How thirsty it is comes
/// from the member's `tree_thirst_state`, the Core's own reading, not from
/// `thirst_level`.
class CohortMemberTree extends Equatable {
  static const String _locale = 'ar_EG';

  /// Null when [json] is not an object, as from a Core older than `tree`.
  static CohortMemberTree? tryFromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final rawSince = json['thirsty_since']?.toString();

    return CohortMemberTree(
      stage: (json['stage'] as num?)?.toInt() ?? 0,
      shape: json['shape']?.toString(),
      thirstySince: rawSince != null ? DateTime.tryParse(rawSince) : null,
    );
  }

  /// 0 when he has no tree.
  final int stage;
  final String? shape;

  /// When the thirst began: null while watered, kept for a tree that died
  /// of thirst.
  final DateTime? thirstySince;

  String get shapeLabel => NotebookItemCatalog.treeShapeLabel(shape);

  @override
  List<Object?> get props => [stage, shape, thirstySince];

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
    if (days <= 0) return 'النهارده';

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
