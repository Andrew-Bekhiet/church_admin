import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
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
      ? const LeavingWords(
          title: 'القانون بيتحفظ',
          explanation: 'لو خرجت دلوقتي مش هتعرف اتحفظ ولا لأ.',
          confirmLabel: 'اخرج',
          cancelLabel: 'استنى',
        )
      : LeavingWords(
          title: 'تسيب التعديلات؟',
          explanation: 'اللي غيّرته لسه ما اتحفظش.',
          confirmLabel: 'سيبها',
          cancelLabel: 'كمّل تعديل',
          onAnswered: (isDiscarded) => AnalyticsService.I.track(
            RuleChangesPromptAnswer(isDiscarded: isDiscarded),
          ),
        );
}
