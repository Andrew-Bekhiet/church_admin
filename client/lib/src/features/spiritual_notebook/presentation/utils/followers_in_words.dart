import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_count_noun.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';

extension FollowersInWords on List<FollowerView> {
  /// None when nobody who follows sees the notebook. One the Core sends
  /// without a name is counted.
  String? get readersInWords {
    final readers = where((follower) => follower.readsSharedAnswers).toList();
    final names = [
      for (final reader in readers)
        if (reader.name.trim().isNotEmpty) reader.name,
    ];
    final nameless = readers.length - names.length;
    final who = [
      ...names,
      if (nameless > 0)
        switch (nameless) {
          1 =>
            names.isEmpty
                ? t.notebookAnswers.readers.servant
                : t.notebookAnswers.readers.anotherServant,
          ArabicCountNoun.dualCount => t.notebookAnswers.readers.twoServants,
          _ => t.notebookAnswers.readers.servants(count: nameless),
        },
    ].join(t.notebook.andSeparator);

    return switch (readers.length) {
      0 => null,
      1 => t.notebookAnswers.readers.oneWillRead(who: who),
      _ => t.notebookAnswers.readers.manyWillRead(who: who),
    };
  }
}
