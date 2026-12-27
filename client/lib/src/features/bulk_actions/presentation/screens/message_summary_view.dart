import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_run_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_run_bottom_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/summary/message_summary_group.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/summary/message_summary_header.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/summary/message_summary_row.dart';
import 'package:church_admin/src/features/bulk_actions/utils/recipient_status_color.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageSummaryView extends StatelessWidget {
  final MessageRunLabels labels;
  final MessageRunPassEnded state;

  const MessageSummaryView({
    required this.labels,
    required this.state,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final remaining = state.remaining.toList();
    final notSentOrOpenFailed = state.notSentOrOpenFailed.toList();
    final skipped = state.skipped.toList();
    final sent = state.sent.toList();
    final barStatuses =
        [...notSentOrOpenFailed, ...skipped, ...remaining, ...sent]
            .where((recipient) => recipient.hasPhone)
            .map((recipient) => recipient.status)
            .toList();
    final retryLabels = state.canUseFallbackChannel ? labels.fallback : null;
    final cubit = context.read<MessageRunCubit>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MessageSummaryHeader(
                state: state,
                barStatuses: barStatuses,
              ),
              MessageSummaryGroup(
                title: texts.notSentGroup.title,
                titleKey: MessageSummaryViewKeys.notSentOrOpenFailedTitle,
                dotColor: RecipientStatus.notSent.colorIn(colorScheme),
                action: switch ((
                  retryLabels,
                  retryLabels?.retryLabel(notSentOrOpenFailed.length),
                )) {
                  (final retryLabels?, final label?) => FilledButton.icon(
                    key: MessageSummaryViewKeys.retryOnFallbackButton,
                    style: theme.primaryContainerFilledButtonStyle,
                    icon: retryLabels.icon,
                    label: Text(label),
                    onPressed: cubit.resumeWithNotSentOrOpenFailedOnFallback,
                  ),
                  _ => null,
                },
                rows: [
                  for (final recipient in notSentOrOpenFailed)
                    MessageSummaryRow(
                      key: MessageSummaryViewKeys.notSentOrOpenFailedFor(
                        recipient.person,
                      ),
                      person: recipient.person,
                      subtitle: Text(
                        recipient.isOpenFailed
                            ? labels.of(recipient).openFailedTitle
                            : texts.summary.markNotSent,
                        key: recipient.isOpenFailed
                            ? MessageSummaryViewKeys.openFailedFor(
                                recipient.person,
                              )
                            : null,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
              MessageSummaryGroup(
                title: texts.summary.skippedTitle,
                titleKey: MessageSummaryViewKeys.skippedTitle,
                dotColor: RecipientStatus.skipped.colorIn(colorScheme),
                rows: [
                  for (final recipient in skipped)
                    MessageSummaryRow(person: recipient.person),
                ],
              ),
              MessageSummaryGroup(
                title: texts.summary.remainingTitle,
                titleKey: MessageSummaryViewKeys.remainingTitle,
                dotColor: RecipientStatus.pending.colorIn(colorScheme),
                isHighlighted: true,
                action: FilledButton.icon(
                  key: MessageSummaryViewKeys.resumeButton,
                  style: theme.primaryContainerFilledButtonStyle,
                  icon: const Icon(Symbols.play_arrow),
                  label: Text(
                    texts.summary.resume(
                      count: remaining.length.inArabicDigits,
                    ),
                  ),
                  onPressed: cubit.resume,
                ),
                rows: [
                  for (final recipient in remaining)
                    MessageSummaryRow(person: recipient.person),
                ],
              ),
              MessageSummaryGroup(
                title: texts.summary.withoutPhoneTitle,
                titleKey: MessageSummaryViewKeys.withoutPhoneTitle,
                dotColor: RecipientStatus.pending.colorIn(colorScheme),
                rows: [
                  for (final recipient in state.withoutPhone)
                    MessageSummaryRow(
                      key: MessageSummaryViewKeys.withoutPhoneFor(
                        recipient.person,
                      ),
                      person: recipient.person,
                      trailing: TextButton.icon(
                        key: MessageSummaryViewKeys.addPhoneFor(
                          recipient.person,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: colorScheme.onSurface,
                          iconColor: colorScheme.onSurface,
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Symbols.chevron_forward),
                        label: Text(texts.summary.addPhone),
                        onPressed: () => unawaited(
                          _openPersonThenRefetchTheirPhones(
                            context,
                            recipient.person,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              MessageSummaryGroup(
                title: texts.summary.sentTitle,
                titleKey: MessageSummaryViewKeys.sentTitle,
                dotColor: RecipientStatus.sent.colorIn(colorScheme),
                isFoldable: !state.hasRemaining,
                rows: [
                  for (final recipient in sent)
                    MessageSummaryRow(
                      key: MessageSummaryViewKeys.sentFor(recipient.person),
                      person: recipient.person,
                      subtitle: switch ((
                        recipient.usesFallbackChannel,
                        labels.of(recipient).reachedByLabel,
                      )) {
                        (true, final reachedByLabel?) => Text(
                          reachedByLabel,
                          key: MessageSummaryViewKeys.reachedByFallbackFor(
                            recipient.person,
                          ),
                        ),
                        _ => null,
                      },
                      trailing: TextButton(
                        key: MessageSummaryViewKeys.markNotSentFor(
                          recipient.person,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: colorScheme.error,
                        ),
                        onPressed: () =>
                            cubit.markNotSentIfSent(recipient.person),
                        child: Text(texts.summary.markNotSent),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: MessageRunBottomBar(
        child: FilledButton(
          key: MessageSummaryViewKeys.finishButton,
          style: theme.primaryContainerFilledButtonStyle.copyWith(
            minimumSize: const WidgetStatePropertyAll(
              Size.fromHeight(48),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.summary.finish),
        ),
      ),
    );
  }

  Future<void> _openPersonThenRefetchTheirPhones(
    BuildContext context,
    Person person,
  ) async {
    final cubit = context.read<MessageRunCubit>();
    await ViewPersonRoute(
      id: person.id,
      person: person,
    ).pushForResult<void>(context);
    if (!context.mounted) return;

    await cubit.refetchPhonesOf(person);
  }
}

abstract final class MessageSummaryViewKeys extends WidgetKeys {
  static const Key notSentOrOpenFailedTitle = ValueKey((
    MessageSummaryViewKeys,
    #notSentOrOpenFailedTitle,
  ));
  static const Key skippedTitle = ValueKey((
    MessageSummaryViewKeys,
    #skippedTitle,
  ));
  static const Key remainingTitle = ValueKey((
    MessageSummaryViewKeys,
    #remainingTitle,
  ));
  static const Key withoutPhoneTitle = ValueKey((
    MessageSummaryViewKeys,
    #withoutPhoneTitle,
  ));
  static const Key sentTitle = ValueKey((MessageSummaryViewKeys, #sentTitle));
  static const Key retryOnFallbackButton = ValueKey((
    MessageSummaryViewKeys,
    #retryOnFallbackButton,
  ));
  static const Key resumeButton = ValueKey((
    MessageSummaryViewKeys,
    #resumeButton,
  ));
  static const Key finishButton = ValueKey((
    MessageSummaryViewKeys,
    #finishButton,
  ));

  static Key notSentOrOpenFailedFor(Person person) =>
      ValueKey((MessageSummaryViewKeys, #notSentOrOpenFailedFor, person.id));

  static Key openFailedFor(Person person) =>
      ValueKey((MessageSummaryViewKeys, #openFailedFor, person.id));

  static Key withoutPhoneFor(Person person) =>
      ValueKey((MessageSummaryViewKeys, #withoutPhoneFor, person.id));

  static Key addPhoneFor(Person person) =>
      ValueKey((MessageSummaryViewKeys, #addPhoneFor, person.id));

  static Key sentFor(Person person) =>
      ValueKey((MessageSummaryViewKeys, #sentFor, person.id));

  static Key reachedByFallbackFor(Person person) =>
      ValueKey((MessageSummaryViewKeys, #reachedByFallbackFor, person.id));

  static Key markNotSentFor(Person person) =>
      ValueKey((MessageSummaryViewKeys, #markNotSentFor, person.id));
}
