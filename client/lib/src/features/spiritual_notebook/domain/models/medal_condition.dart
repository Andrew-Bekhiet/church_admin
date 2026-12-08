import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// What earns a locked medal (`condition`): reaching [atLeast] of what its
/// [type] counts.
class MedalCondition extends Equatable {
  /// Null when [json] is not an object.
  static MedalCondition? tryFromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;

    return MedalCondition(
      type: MedalConditionType.tryParse(json['type']?.toString()),
      atLeast: (json['at_least'] as num?)?.toInt() ?? 0,
    );
  }

  /// Null for a type this app does not know.
  final MedalConditionType? type;
  final int atLeast;

  /// What earns it, in words; null for a type this app does not know.
  String? get description => type?.earnedBy(atLeast);

  @override
  List<Object?> get props => [type, atLeast];

  const MedalCondition({required this.type, required this.atLeast});
}
