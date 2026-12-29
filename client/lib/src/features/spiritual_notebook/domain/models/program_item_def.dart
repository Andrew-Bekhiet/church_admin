import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'program_item_def.freezed.dart';
part 'program_item_def.g.dart';

@coreModel
@coreFromJson
class ProgramItemDef with _$ProgramItemDef {
  @JsonKey(defaultValue: '')
  final String key;

  /// An absent type is a check; a type this version does not know counts,
  /// as the Core may add types.
  @JsonKey(
    defaultValue: CoreItemType.check,
    unknownEnumValue: CoreItemType.count,
  )
  final CoreItemType type;

  @JsonKey(defaultValue: 1)
  final int target;

  @JsonKey(defaultValue: false)
  final bool core;

  final String? reminderTime;

  final String? calendar;

  const ProgramItemDef({
    required this.key,
    required this.type,
    required this.target,
    required this.core,
    this.reminderTime,
    this.calendar,
  });

  factory ProgramItemDef.fromJson(Json json) => _$ProgramItemDefFromJson(json);
}
