import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_in_words.dart';

extension MedalCollectionInWords on MedalCollection {
  /// «٢ من ١٤ وسام».
  String countIn(Translations texts) => texts.notebookMedals.collection.count(
    value: earned.length.inArabicDigits,
    goal: totalCount.inArabicDigits,
  );

  /// «٢ من ١٤ وسام · الجاي: ٣٠ يوم ثبات», the member page's line.
  String summaryIn(Translations texts) => [
    countIn(texts),
    if (next case final next?)
      texts.notebookMedals.collection.next(medal: next.nameIn(texts)),
  ].join(' · ');
}
