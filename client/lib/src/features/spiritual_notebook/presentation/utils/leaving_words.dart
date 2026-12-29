import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

/// What the question before leaving says.
class LeavingWords {
  final String title;
  final String explanation;
  final String confirmLabel;
  final String cancelLabel;

  /// Told whether he chose to leave.
  final ValueChanged<bool>? onAnswered;

  const LeavingWords({
    required this.title,
    required this.explanation,
    required this.confirmLabel,
    required this.cancelLabel,
    this.onAnswered,
  });

  /// Leaving during a save discards nothing, so it is not counted.
  factory LeavingWords.ruleEditor({required bool isSaving}) => isSaving
      ? LeavingWords(
          title: t.notebookRules.ruleEditor.savingTitle,
          explanation: t.notebookRules.ruleEditor.savingExplanation,
          confirmLabel: t.notebook.leaving.leave,
          cancelLabel: t.notebook.leaving.wait,
        )
      : LeavingWords(
          title: t.notebookRules.ruleEditor.leaveTitle,
          explanation: t.notebookRules.ruleEditor.leaveExplanation,
          confirmLabel: t.notebookRules.ruleEditor.discard,
          cancelLabel: t.notebookRules.ruleEditor.keepEditing,
          onAnswered: (isDiscarded) => AnalyticsService.I.track(
            RuleChangesPromptAnswer(isDiscarded: isDiscarded),
          ),
        );
}
