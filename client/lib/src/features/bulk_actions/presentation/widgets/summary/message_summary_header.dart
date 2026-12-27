import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/recipient_status_bar.dart';
import 'package:material_ui/material_ui.dart';

class MessageSummaryHeader extends StatelessWidget {
  final MessageRunPassEnded state;
  final List<RecipientStatus> barStatuses;

  const MessageSummaryHeader({
    required this.state,
    required this.barStatuses,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final total = state.recipients.length;
    final unreachedCount = total - state.sent.length;
    final withPhoneCount = state.withPhone.length;
    final countSpan = TextSpan(
      text: texts.summaryHeader.unreachedOfTotal(
        unreached: unreachedCount.inArabicDigits,
        total: total.inArabicDigits,
      ),
      style: textTheme.titleMedium,
    );

    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: 20,
        end: 20,
        top: 24,
        bottom: 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            state.hasRemaining
                ? texts.summaryHeader.stopped
                : texts.summaryHeader.finished,
            style: textTheme.headlineMedium,
          ),
          Text.rich(
            key: MessageSummaryHeaderKeys.subtitle,
            TextSpan(
              children: switch ((
                state.hasRemaining,
                unreachedCount,
              )) {
                (true, _) => [
                  TextSpan(text: texts.summaryHeader.remainingPrefix),
                  countSpan,
                  TextSpan(
                    text: texts.summaryHeader.notSentYetTail(
                      count: unreachedCount,
                    ),
                  ),
                ],

                (false, 0) => [
                  TextSpan(
                    text: texts.summaryHeader.allOpenedNoneCorrected,
                  ),
                ],

                (false, _) => [
                  TextSpan(text: texts.summaryHeader.passedEveryonePrefix),
                  countSpan,
                  TextSpan(
                    text: texts.summaryHeader.notSentTail(
                      count: unreachedCount,
                    ),
                  ),
                ],
              },
            ),
            style: textTheme.bodyLarge,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 6),
            child: RecipientStatusBar(statuses: barStatuses),
          ),
          Text(
            key: MessageSummaryHeaderKeys.phoneCounts,
            texts.summaryHeader.phoneCounts(
              count: withPhoneCount,
              withoutPhone: state.withoutPhone.length,
            ),
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class MessageSummaryHeaderKeys extends WidgetKeys {
  static const Key subtitle = ValueKey((MessageSummaryHeaderKeys, #subtitle));
  static const Key phoneCounts = ValueKey((
    MessageSummaryHeaderKeys,
    #phoneCounts,
  ));
}
