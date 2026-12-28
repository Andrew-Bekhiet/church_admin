import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before an editor is left with work it would lose sight of.
class UnsavedRuleChangesGuard extends StatelessWidget {
  final bool hasUnsavedChanges;

  /// Whether a save is on its way, which leaving does not call back.
  final bool isSaving;
  final Widget child;

  const UnsavedRuleChangesGuard({
    required this.hasUnsavedChanges,
    required this.isSaving,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !hasUnsavedChanges && !isSaving,
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) return;
      unawaited(
        isSaving
            ? _popAfterConfirmingLeavingASave(context, result)
            : _popAfterConfirmingDiscard(context, result),
      );
    },
    child: child,
  );

  Future<void> _popAfterConfirmingDiscard(
    BuildContext context,
    Object? result,
  ) async {
    final leaves = await showDialog<bool>(
      context: context,
      builder: (context) => const ConfirmationDialog(
        title: 'تسيب التعديلات؟',
        explanation: 'اللي غيّرته لسه ما اتحفظش.',
        confirmLabel: 'سيبها',
        cancelLabel: 'كمّل تعديل',
        isDestructive: true,
      ),
    );
    AnalyticsService.I.track(
      RuleChangesPromptAnswer(isDiscarded: leaves ?? false),
    );
    if ((leaves ?? false) && context.mounted) context.popIfCurrent(result);
  }

  Future<void> _popAfterConfirmingLeavingASave(
    BuildContext context,
    Object? result,
  ) async {
    final leaves = await showDialog<bool>(
      context: context,
      builder: (context) => const ConfirmationDialog(
        title: 'القانون بيتحفظ',
        explanation: 'لو خرجت دلوقتي مش هتعرف اتحفظ ولا لأ.',
        confirmLabel: 'اخرج',
        cancelLabel: 'استنى',
      ),
    );
    if (!(leaves ?? false) || !context.mounted) return;
    // The save may have failed while the question stood.
    final guard = context.widget as UnsavedRuleChangesGuard;
    if (!guard.isSaving && guard.hasUnsavedChanges) {
      return guard._popAfterConfirmingDiscard(context, result);
    }
    context.popIfCurrent(result);
  }
}
