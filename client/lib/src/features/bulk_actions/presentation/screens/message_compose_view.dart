import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_bubble.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_run_app_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/message_run_bottom_bar.dart';
import 'package:church_admin/src/features/message_templates/presentation/message_template_editing_controller.dart';
import 'package:church_admin/src/features/message_templates/presentation/widgets/message_template_field.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageComposeView extends StatelessWidget {
  final String title;
  final MessageRunComposing state;
  final MessageTemplateEditingController templateController;

  const MessageComposeView({
    required this.title,
    required this.state,
    required this.templateController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).bulkActions;
    final theme = Theme.of(context);
    final cubit = context.read<MessageRunCubit>();
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final previewRecipient = state.withPhone.firstOrNull;
    final withPhoneCount = state.withPhone.length;
    final withoutPhoneCount = state.withoutPhone.length;
    final anyoneHasAPhone = withPhoneCount > 0;

    return Scaffold(
      appBar: MessageRunAppBar(
        title: title,
        selectedCount: state.recipients.length,
        onCancel: () => Navigator.of(context).pop(),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          end: 16,
          top: 8,
          bottom: 16,
        ),
        children: [
          MessageTemplateField(
            label: texts.compose.messageForAll,
            controller: templateController,
          ),
          if (previewRecipient != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    texts.compose.previewForFirst(
                      name: previewRecipient.person.name,
                    ),
                    style: textTheme.titleSmall,
                  ),
                  MessageBubble(
                    child: ListenableBuilder(
                      listenable: templateController,
                      builder: (_, _) => Text(
                        templateController.template.renderFor(
                          previewRecipient.person,
                        ),
                        key: MessageComposeViewKeys.preview,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Card.filled(
            color: colorScheme.secondaryContainer,
            margin: const EdgeInsetsDirectional.only(top: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Icon(
                        Symbols.chat,
                        color: colorScheme.onSecondaryContainer,
                      ),
                      Expanded(
                        child: Text(
                          texts.compose.willOpenChats(
                            withPhone: withPhoneCount.inArabicDigits,
                            total: state.recipients.length.inArabicDigits,
                          ),
                          style: textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (withoutPhoneCount > 0)
                    Row(
                      spacing: 12,
                      children: [
                        Icon(
                          Symbols.warning,
                          color: colorScheme.onSecondaryContainer,
                        ),
                        Expanded(
                          child: Text(
                            key: MessageComposeViewKeys.withoutPhoneNote,
                            anyoneHasAPhone
                                ? texts.compose.withoutPhoneInSummary(
                                    count: withoutPhoneCount,
                                  )
                                : texts.compose.withoutPhoneAddFirst(
                                    count: withoutPhoneCount,
                                  ),
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          SwitchListTile(
            key: MessageComposeViewKeys.opensNextChatOnReturnSwitch,
            contentPadding: const EdgeInsetsDirectional.only(
              start: 4,
              end: 4,
              top: 8,
            ),
            title: Text(
              texts.compose.autoOpenNext,
              style: textTheme.titleSmall,
            ),
            subtitle: Text(
              texts.compose.autoOpenNextHint(
                seconds: MessageRunCubit.nextChatDelay.inSeconds,
              ),
            ),
            value: state.opensNextChatOnReturn,
            onChanged: (isEnabled) =>
                cubit.setOpensNextChatOnReturn(isEnabled: isEnabled),
          ),
        ],
      ),
      bottomNavigationBar: MessageRunBottomBar(
        child: ListenableBuilder(
          listenable: templateController,
          builder: (_, _) {
            final canStart =
                anyoneHasAPhone &&
                templateController.template.text.trim().isNotEmpty;

            return FilledButton.icon(
              key: MessageComposeViewKeys.startButton,
              style: theme.primaryContainerFilledButtonStyle.copyWith(
                minimumSize: const WidgetStatePropertyAll(
                  Size.fromHeight(56),
                ),
              ),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Symbols.chevron_forward),
              label: Text(texts.compose.start(count: withPhoneCount)),
              onPressed: canStart
                  ? () => cubit.saveTextAndStart(templateController.template)
                  : null,
            );
          },
        ),
      ),
    );
  }
}

abstract final class MessageComposeViewKeys extends WidgetKeys {
  static const Key preview = ValueKey((MessageComposeViewKeys, #preview));
  static const Key withoutPhoneNote = ValueKey((
    MessageComposeViewKeys,
    #withoutPhoneNote,
  ));
  static const Key opensNextChatOnReturnSwitch = ValueKey((
    MessageComposeViewKeys,
    #opensNextChatOnReturnSwitch,
  ));
  static const Key startButton = ValueKey((
    MessageComposeViewKeys,
    #startButton,
  ));
}
