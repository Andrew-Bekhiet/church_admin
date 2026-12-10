import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'medal_collection.freezed.dart';
part 'medal_collection.g.dart';

@Freezed(copyWith: false)
@JsonSerializable(createToJson: false, fieldRename: FieldRename.snake)
class MedalCollection with _$MedalCollection {
  @JsonKey(readValue: CoreJson.objects, defaultValue: <EarnedMedal>[])
  final List<EarnedMedal> earned;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <LockedMedal>[])
  final List<LockedMedal> locked;

  int get totalCount => earned.length + locked.length;

  const MedalCollection({
    required this.earned,
    required this.locked,
  });

  factory MedalCollection.fromJson(Json json) =>
      _$MedalCollectionFromJson(json);
}
