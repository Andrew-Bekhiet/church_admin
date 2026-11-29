import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageComposeView extends StatelessWidget {
  final String title;
  final MessageRunComposing state;
  final MessageTemplateEditingController templateController;
  final bool startsFromLastSentText;
  final ValueChanged<bool> onOpensNextChatOnReturnChanged;
  final ValueChanged<MessageTemplate> onStart;

  const MessageComposeView({
    required this.title,
    required this.state,
    required this.templateController,
    required this.startsFromLastSentText,
    required this.onOpensNextChatOnReturnChanged,
    required this.onStart,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final previewRecipient = state.withPhone.firstOrNull;
    final withPhoneCount = state.withPhone.length;
    final withoutPhoneCount = state.withoutPhone.length;
    final withPhonePeople = withPhoneCount.phrasedWith(
      one: 'مخدوم واحد',
      two: 'مخدومَين',
      plural: 'مخدومين',
      singularAccusative: 'مخدومًا',
    );

    return Scaffold(
      appBar: MessageRunAppBar(
        title: title,
        selectedCount: state.recipients.length,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                end: 16,
                top: 8,
                bottom: 16,
              ),
              children: [
                Text('الرسالة للجميع', style: textTheme.titleSmall),
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 6),
                  child: MessageTemplateField(
                    controller: templateController,
                    trailing: startsFromLastSentText
                        ? Text(
                            'نص آخر مرة',
                            key: MessageComposeViewKeys.lastSentTextNote,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          )
                        : null,
                  ),
                ),
                if (previewRecipient != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        Text(
                          'معاينة لأول مخدوم: ${previewRecipient.person.name}',
                          style: textTheme.titleSmall,
                        ),
                        MessageBubble(
                          child: ListenableBuilder(
                            listenable: templateController,
                            builder: (context, _) => Text(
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
                                'ستُفتح محادثة مع '
                                '${withPhoneCount.inArabicDigits} من '
                                '${state.recipients.length.inArabicDigits}',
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
                                  withoutPhoneCount == 1
                                      ? 'مخدوم واحد بدون رقم هاتف — ستجده في '
                                            'الملخص لتضيف رقمه'
                                      : '${withoutPhoneCount.inArabicDigits} '
                                            'بدون رقم هاتف — ستجدهم في الملخص '
                                            'لتضيف أرقامهم',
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
                    'افتح المحادثة التالية تلقائيًا',
                    style: textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    'بعد ${MessageRunCubit.nextChatDelay.inSeconds.inArabicDigits} '
                    'ثوانٍ من رجوعك، ويمكنك إلغاؤها أو تغيير هذا أثناء الإرسال',
                  ),
                  value: state.opensNextChatOnReturn,
                  onChanged: onOpensNextChatOnReturnChanged,
                ),
              ],
            ),
          ),
          MessageRunBottomBar(
            child: ListenableBuilder(
              listenable: templateController,
              builder: (context, _) {
                final canStart =
                    withPhoneCount > 0 &&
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
                  label: Text('ابدأ مع $withPhonePeople'),
                  onPressed: canStart
                      ? () => onStart(templateController.template)
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class MessageComposeViewKeys extends WidgetKeys {
  static const Key preview = ValueKey((MessageComposeViewKeys, #preview));
  static const Key lastSentTextNote = ValueKey((
    MessageComposeViewKeys,
    #lastSentTextNote,
  ));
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
