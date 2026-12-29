import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_button_label.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed under an editor: [note] says who a save reaches and [error] why the
/// last one failed.
class RuleSaveBar extends StatelessWidget {
  final String label;
  final bool isSaving;

  final VoidCallback? onSave;
  final String? note;
  final String? error;

  const RuleSaveBar({
    required this.label,
    required this.isSaving,
    required this.onSave,
    this.note,
    this.error,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final colors = SpiritualNotebookColors.of(context);

    return Material(
      color: colorScheme.surfaceContainerLowest,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              if (error case final error?)
                AnnouncedErrorText(
                  error,
                  textKey: RuleSaveBarKeys.error,
                  textAlign: TextAlign.center,
                ),
              if (note case final note?)
                Text(
                  note,
                  key: RuleSaveBarKeys.note,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              FilledButton(
                key: RuleSaveBarKeys.save,
                style: colors.submitButtonStyle,
                onPressed: isSaving ? null : onSave,
                child: ServantProgressButtonLabel(
                  label: label,
                  maxLines: null,
                  isInProgress: isSaving,
                  progressKey: RuleSaveBarKeys.progress,
                  progressColor: colors.onNeutralContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class RuleSaveBarKeys extends WidgetKeys {
  static const Key save = ValueKey((RuleSaveBarKeys, #save));
  static const Key note = ValueKey((RuleSaveBarKeys, #note));
  static const Key error = ValueKey((RuleSaveBarKeys, #error));
  static const Key progress = ValueKey((RuleSaveBarKeys, #progress));
}
