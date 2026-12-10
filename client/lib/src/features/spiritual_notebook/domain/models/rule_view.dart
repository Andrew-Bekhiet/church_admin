import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_view.freezed.dart';
part 'rule_view.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class RuleView with _$RuleView {
  /// [key] of the rule's `set_by`.
  static Object? _inSetBy(Map<dynamic, dynamic> json, String key) =>
      CoreJson.object(json, 'set_by')[key];

  /// A source this version does not know is the stage's.
  @JsonKey(
    defaultValue: RuleSource.program,
    unknownEnumValue: RuleSource.program,
  )
  final RuleSource source;

  @JsonKey(name: 'kind', readValue: _inSetBy, defaultValue: 'program')
  final String setByKind;

  @JsonKey(name: 'name', readValue: _inSetBy)
  final String? setByName;

  final String? effectiveDate;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <RuleWeekday>[])
  final List<RuleWeekday> weekdays;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <RuleItem>[])
  final List<RuleItem> offeredItems;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final RuleView? upcoming;

  const RuleView({
    required this.source,
    required this.setByKind,
    required this.weekdays,
    required this.offeredItems,
    this.setByName,
    this.effectiveDate,
    this.upcoming,
  });

  factory RuleView.fromJson(Json json) => _$RuleViewFromJson(json);
}
