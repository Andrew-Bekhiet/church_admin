import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'medal_collection.freezed.dart';
part 'medal_collection.g.dart';

/// A profile's medals (`/medals`): the Core lists each part in medal_def's
/// `sort_order`.
@coreModel
@coreFromJson
class MedalCollection with _$MedalCollection {
  // Where a locked medal without progress ranks for [next]: after any with
  // progress.
  static const double _noProgress = -1;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <EarnedMedal>[])
  final List<EarnedMedal> earned;

  @JsonKey(readValue: CoreJson.objects, defaultValue: <LockedMedal>[])
  final List<LockedMedal> locked;

  int get totalCount => earned.length + locked.length;

  /// «٢ من ١٤ وسام».
  String get countInWords => t.notebookMedals.collection.count(
    value: earned.length.inArabicDigits,
    goal: totalCount.inArabicDigits,
  );

  /// The medal earned last; of two earned the same day, the later in the
  /// Core's order.
  EarnedMedal? get lastEarned =>
      maxBy(earned.reversed, (medal) => medal.awardedOn?.wire ?? '');

  /// The locked medal closest to its goal; of two as close, the first in
  /// the Core's order.
  LockedMedal? get next =>
      maxBy(locked, (medal) => medal.progress?.ratio ?? _noProgress);

  /// «٢ من ١٤ وسام · الجاي: ٣٠ يوم ثبات», the member page's line.
  String get summaryInWords => [
    countInWords,
    if (next case final next?)
      t.notebookMedals.collection.next(medal: next.definition.title),
  ].join(' · ');

  /// The medals of each category that has any, in [MedalCategory]'s order:
  /// the earned ones first, each part in the Core's order.
  Map<MedalCategory, List<Medal>> get byCategory => {
    for (final category in MedalCategory.values)
      if (<Medal>[
            ...earned,
            ...locked,
          ].where((medal) => medal.category == category).toList()
          case final medals when medals.isNotEmpty)
        category: medals,
  };

  const MedalCollection({
    required this.earned,
    required this.locked,
  });

  factory MedalCollection.fromJson(Json json) =>
      _$MedalCollectionFromJson(json);
}
