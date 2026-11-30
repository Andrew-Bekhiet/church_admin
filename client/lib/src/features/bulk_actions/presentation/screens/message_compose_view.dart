import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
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
            label: 'الرسالة للجميع',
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
                            anyoneHasAPhone
                                ? _findThemInTheSummaryNote(withoutPhoneCount)
                                : _addNumbersFromTheirPagesFirstNote(
                                    withoutPhoneCount,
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
              'افتح المحادثة التالية تلقائيًا',
              style: textTheme.titleSmall,
            ),
            subtitle: Text(
              'بعد ${BulkActionsPhrases.secondsInWords(MessageRunCubit.nextChatDelay.inSeconds)} '
              'من رجوعك، ويمكنك إلغاؤها أو تغيير هذا أثناء الإرسال',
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
          builder: (context, _) {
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
              label: Text('ابدأ مع ${_withPhonePeople(withPhoneCount)}'),
              onPressed: canStart
                  ? () => cubit.saveTextAndStart(templateController.template)
                  : null,
            );
          },
        ),
      ),
    );
  }

  String _withPhonePeople(int count) {
    final inPlural = '${count.inArabicDigits} مخدومين';

    return Intl.plural(
      count,
      zero: inPlural,
      one: 'مخدوم واحد',
      two: 'مخدومَين',
      few: inPlural,
      many: '${count.inArabicDigits} مخدومًا',
      other: '${count.inArabicDigits} مخدوم',
      locale: BulkActionsPhrases.locale,
    );
  }

  String _findThemInTheSummaryNote(int count) {
    const findThemInTheSummary =
        'بدون رقم هاتف — ستجدهم في الملخص لتضيف أرقامهم';

    return Intl.plural(
      count,
      one: 'مخدوم واحد بدون رقم هاتف — ستجده في الملخص لتضيف رقمه',
      two: 'مخدومان بدون رقم هاتف — ستجدهما في الملخص لتضيف رقميهما',
      few: '${count.inArabicDigits} مخدومين $findThemInTheSummary',
      many: '${count.inArabicDigits} مخدومًا $findThemInTheSummary',
      other: '${count.inArabicDigits} مخدوم $findThemInTheSummary',
      locale: BulkActionsPhrases.locale,
    );
  }

  String _addNumbersFromTheirPagesFirstNote(int count) {
    const addTheirNumbersFromTheirPagesFirst =
        'لا يوجد رقم هاتف لأيٍّ منهم — أضف أرقامهم من صفحاتهم أولًا';

    return Intl.plural(
      count,
      one: 'هذا المخدوم بدون رقم هاتف — أضف رقمه من صفحته أولًا',
      two: 'المخدومان بدون رقم هاتف — أضف رقميهما من صفحتيهما أولًا',
      few: addTheirNumbersFromTheirPagesFirst,
      many: addTheirNumbersFromTheirPagesFirst,
      other: addTheirNumbersFromTheirPagesFirst,
      locale: BulkActionsPhrases.locale,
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
