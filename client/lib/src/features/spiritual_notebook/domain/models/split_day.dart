import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'split_day.freezed.dart';
part 'split_day.g.dart';

@coreModel
@coreFromJson
class SplitDay with _$SplitDay {
  @JsonKey(defaultValue: '')
  final String date;

  @JsonKey(defaultValue: 1)
  final int fromVerse;

  @JsonKey(defaultValue: 1)
  final int toVerse;

  const SplitDay({
    required this.date,
    required this.fromVerse,
    required this.toVerse,
  });

  factory SplitDay.fromJson(Json json) => _$SplitDayFromJson(json);
}
