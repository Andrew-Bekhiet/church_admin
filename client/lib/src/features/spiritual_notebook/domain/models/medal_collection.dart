import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// A profile's medals (`/medals`): the Core lists each part in medal_def's
/// `sort_order`.
class MedalCollection extends Equatable {
  /// Where a locked medal without progress ranks for [next]: after any with
  /// progress.
  static const double _noProgress = -1;

  final List<EarnedMedal> earned;
  final List<LockedMedal> locked;

  int get totalCount => earned.length + locked.length;

  /// «٢ من ١٤ وسام».
  String get countInWords =>
      '${earned.length.inArabicDigits} من ${totalCount.inArabicDigits} وسام';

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
    if (next case final next?) 'الجاي: ${next.definition.name}',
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

  @override
  List<Object?> get props => [earned, locked];

  const MedalCollection({
    required this.earned,
    required this.locked,
  });

  factory MedalCollection.fromJson(Map<String, dynamic> json) {
    final rawEarned = json['earned'];
    final rawLocked = json['locked'];

    return MedalCollection(
      earned: rawEarned is List
          ? rawEarned
                .whereType<Map<String, dynamic>>()
                .map(EarnedMedal.fromJson)
                .toList()
          : const [],
      locked: rawLocked is List
          ? rawLocked
                .whereType<Map<String, dynamic>>()
                .map(LockedMedal.fromJson)
                .toList()
          : const [],
    );
  }
}
