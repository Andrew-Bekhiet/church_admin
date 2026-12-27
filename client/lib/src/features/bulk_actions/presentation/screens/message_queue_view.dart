import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_run_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/current_recipient_card.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/message_queue_bottom_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/open_failed_notice.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/pass_progress.dart';
import 'package:church_admin/src/features/bulk_actions/utils/bulk_actions_phrases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageQueueView extends StatelessWidget {
  static const int _upNextNamesShown = 2;

  final String title;
  final MessageRunLabels labels;
  final MessageRunSending state;

  const MessageQueueView({
    required this.title,
    required this.labels,
    required this.state,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final upNext = state.remainingAfterCurrent.toList();
    final cubit = context.read<MessageRunCubit>();
    final current = state.current;
    final currentLabels = labels.of(current);
    final sendInsteadLabels = state.canMoveCurrentToFallback
        ? labels.fallback
        : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) cubit.stop();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(title),
          actions: [
            TextButton.icon(
              key: MessageQueueViewKeys.stopButton,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.onSurface,
                iconColor: colorScheme.onSurface,
              ),
              icon: const Icon(Symbols.stop),
              label: Text(texts.queue.stop),
              onPressed: cubit.stop,
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            end: 16,
            top: 4,
            bottom: 12,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: PassProgress(state: state),
            ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              secondary: const Icon(Symbols.bolt),
              title: Text(
                texts.queue.autoOpenNext,
                style: textTheme.titleSmall,
              ),
              value: state.opensNextChatOnReturn,
              onChanged: (isEnabled) =>
                  cubit.setOpensNextChatOnReturn(isEnabled: isEnabled),
            ),
            CurrentRecipientCard(
              key: ValueKey(current.person.id),
              recipient: current,
              chatState: state.chatState,
              openFailedNotice: state.chatState == CurrentChatState.failedToOpen
                  ? OpenFailedNotice(
                      title: currentLabels.openFailedTitle,
                      reason: currentLabels.openFailedReason,
                      sendInstead: switch (sendInsteadLabels) {
                        MessageChannelLabels(
                          sendInsteadLabel: final label?,
                          :final icon,
                        ) =>
                          (
                            label: label,
                            icon: icon,
                            onPressed: () => unawaited(
                              cubit.moveCurrentToFallbackAndOpenChat(),
                            ),
                          ),
                        _ => null,
                      },
                    )
                  : null,
              onEditMessage: cubit.editCurrentMessage,
              onSelectPhone: cubit.selectPhone,
              onCancelNextChatCountdown: cubit.cancelNextChatCountdown,
            ),
            if (upNext.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 4,
                  end: 4,
                  top: 10,
                ),
                child: Text.rich(
                  key: MessageQueueViewKeys.upNext,
                  TextSpan(
                    children: [
                      TextSpan(
                        text: texts.queue.upNextPrefix,
                        style: textTheme.labelLarge,
                      ),
                      TextSpan(text: _upNextNames(upNext)),
                    ],
                  ),
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: MessageQueueBottomBar(
          state: state,
          channelIcon: currentLabels.icon,
          openChatLabel: currentLabels.openChatLabel,
          nextChatDelay: MessageRunCubit.nextChatDelay,
          onOpenChat: () => unawaited(cubit.openCurrentChat()),
          onSkip: cubit.skipCurrent,
          onConfirmSent: cubit.confirmSentAndShowNext,
          onMarkNotSent: cubit.markNotSentAndShowNext,
          onCancelNextChatCountdown: cubit.cancelNextChatCountdown,
        ),
      ),
    );
  }

  String _upNextNames(List<Recipient> upNext) {
    final shownNames = upNext
        .take(_upNextNamesShown)
        .map((recipient) => recipient.person.name)
        .join(t.bulkActions.queue.namesSeparator);
    final othersCount = upNext.length - _upNextNamesShown;

    if (othersCount <= 0) return shownNames;

    final others = Intl.plural(
      othersCount,
      one: 'آخر',
      two: 'آخران',
      few: '${othersCount.inArabicDigits} آخرين',
      other: '${othersCount.inArabicDigits} آخر',
      locale: BulkActionsPhrases.locale,
    );

    return '$shownNames و$others';
  }
}

abstract final class MessageQueueViewKeys extends WidgetKeys {
  static const Key stopButton = ValueKey((MessageQueueViewKeys, #stopButton));
  static const Key upNext = ValueKey((MessageQueueViewKeys, #upNext));
}
