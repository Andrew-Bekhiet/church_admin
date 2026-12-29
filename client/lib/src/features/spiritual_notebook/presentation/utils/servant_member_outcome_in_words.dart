import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_skip_reason.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/level_saved_words.dart';

extension ServantMemberOutcomeInWords on ServantMemberOutcome {
  /// None for an encouragement sent: its button says so.
  String? get messageInWords => switch (this) {
    RefreshFailed() => t.notebookClass.member.loadFailed,
    EncouragementSkipped(reason: EncouragementSkipReason.notLinked) =>
      t.notebookClass.encouragement.notLinked,
    EncouragementSkipped() => t.notebookClass.encouragement.notSent,
    EncouragementFailed(error: CoreRateLimitedException()) =>
      t.notebookClass.encouragement.dailyLimit,
    EncouragementFailed(:final error) => error.userMessage,
    LevelSaved(:final levelSince) => levelSince.levelSavedFromDayInWords,
    LevelSaveFailed(:final error) => error.ruleOrLevelSaveErrorInWords,
    EncouragementSent() => null,
  };
}
