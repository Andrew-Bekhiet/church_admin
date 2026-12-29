import 'package:church_admin/src/core/utils/arabic_count_noun.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_followers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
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
          1 => names.isEmpty ? 'خادم' : 'خادم كمان',
          ArabicCountNoun.dualCount => 'خادمين',
          _ => '${nameless.inArabicDigits} خدام',
        },
    ].join(' و');

    return switch (readers.length) {
      0 => null,
      1 => '$who هيقراها',
      _ => '$who هيقروها',
    };
  }
}

extension AnswerFollowersInWords on AnswerFollowersState {
  /// What the writer is told about who reads an answer of [visibility].
  String inWordsFor(AnswerVisibility visibility) => switch ((
    visibility,
    this,
  )) {
    (AnswerVisibility.private, _) => '${visibility.label}، محدش بيقراها غيرك',

    (_, AnswerFollowersLoading()) => '${visibility.label}، بنجيب أساميهم',

    (_, AnswerFollowersFailed()) =>
      '${visibility.label}، ومعرفناش نجيب أساميهم دلوقتي',

    (_, AnswerFollowersLoaded(:final followers)) => [
      visibility.label,
      followers.readersInWords ?? 'ومفيش حد بيشوف نوتتك دلوقتي',
    ].join('، '),
  };
}
