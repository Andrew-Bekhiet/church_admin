import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'verse_split.freezed.dart';
part 'verse_split.g.dart';

/// What a split would give each day (`GET /v1/bible/split`).
@coreModel
@coreFromJson
class VerseSplit with _$VerseSplit {
  @JsonKey(defaultValue: 0)
  final int verseCount;

  @JsonKey(defaultValue: '')
  final String lastDay;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <SplitDay>[])
  final List<SplitDay> days;

  const VerseSplit({
    required this.verseCount,
    required this.lastDay,
    required this.days,
  });

  factory VerseSplit.fromJson(Json json) => _$VerseSplitFromJson(json);
}
