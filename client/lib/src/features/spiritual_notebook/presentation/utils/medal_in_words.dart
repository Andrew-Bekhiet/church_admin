import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_condition_in_words.dart';

extension MedalInWords on Medal {
  String nameIn(Translations texts) =>
      texts.notebookMedals.name(medal: definition);

  /// What earns it, in words. An earned medal, which comes without its
  /// condition, takes the catalog's description.
  String earnedByIn(Translations texts) =>
      switch (this) {
        LockedMedal(:final condition?) => condition.earnedByIn(texts),
        _ => null,
      } ??
      texts.notebookMedals.description(medal: definition);
}
