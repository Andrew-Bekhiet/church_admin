import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_condition_type_in_words.dart';

extension LockedMedalInWords on LockedMedal {
  /// What is still missing, in words («يومين»); null without [progress].
  String? remainingIn(Translations texts) => switch (progress) {
    final progress? =>
      condition?.type?.amountIn(texts, progress.remaining) ??
          progress.remaining.inArabicDigits,
    null => null,
  };
}
