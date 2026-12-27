import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/recipient_status_bar.dart';
import 'package:church_admin/src/features/bulk_actions/utils/bulk_actions_phrases.dart';
import 'package:material_ui/material_ui.dart';

class PassProgress extends StatelessWidget {
  final MessageRunSending state;

  const PassProgress({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 8,
          children: [
            Text(
              (state.currentIndexInPass + 1).inArabicDigits,
              style: textTheme.headlineMedium,
            ),
            Flexible(
              child: Text(
                'من ${state.passIndices.length.inArabicDigits} '
                '${BulkActionsPhrases.haveAPhoneAgreeingWith(state.passIndices.length)}',
                key: PassProgressKeys.passSize,
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (state.isResumedPass)
              DecoratedBox(
                key: PassProgressKeys.resumedChip,
                decoration: ShapeDecoration(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  color: colorScheme.secondaryContainer,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    Translations.of(context).bulkActions.passProgress.resumed,
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
          ],
        ),
        RecipientStatusBar(
          statuses: [
            for (final recipient in state.passRecipients) recipient.status,
          ],
          currentIndex: state.currentIndexInPass,
        ),
      ],
    );
  }
}

abstract final class PassProgressKeys extends WidgetKeys {
  static const Key passSize = ValueKey((PassProgressKeys, #passSize));
  static const Key resumedChip = ValueKey((PassProgressKeys, #resumedChip));
}
