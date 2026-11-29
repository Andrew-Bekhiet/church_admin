import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class MessageSummaryHeader extends StatelessWidget {
  static const List<RecipientStatus> _groupOrder = [
    RecipientStatus.notSent,
    RecipientStatus.openFailed,
    RecipientStatus.skipped,
    RecipientStatus.pending,
    RecipientStatus.sent,
  ];

  final MessageRunPassEnded state;

  const MessageSummaryHeader({required this.state, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final total = state.recipients.length;
    final unreachedCount = total - state.sent.length;
    final withPhoneCount = state.withPhone.length;
    final countSpan = TextSpan(
      text: '${unreachedCount.inArabicDigits} من ${total.inArabicDigits}',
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
            state.hasRemaining ? 'توقّف الإرسال' : 'انتهى الإرسال',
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
                  const TextSpan(text: 'بقي '),
                  countSpan,
                  TextSpan(
                    text: Intl.plural(
                      unreachedCount,
                      one: ' لم تُرسل له بعد — راجعه بالأسفل.',
                      two: ' لم تُرسل لهما بعد — راجعهما بالأسفل.',
                      other: ' لم تُرسل لهم بعد — راجعهم بالأسفل.',
                      locale: BulkActionsPhrases.locale,
                    ),
                  ),
                ],

                (false, 0) => [
                  const TextSpan(
                    text:
                        'فُتحت المحادثات مع الجميع ولم تصحّح '
                        'أيًّا منها.',
                  ),
                ],

                (false, _) => [
                  const TextSpan(text: 'مررتَ على الجميع. بقي '),
                  countSpan,
                  TextSpan(
                    text: Intl.plural(
                      unreachedCount,
                      one: ' لم تُرسل له — تابعه بالأسفل.',
                      two: ' لم تُرسل لهما — تابعهما بالأسفل.',
                      other: ' لم تُرسل لهم — تابعهم بالأسفل.',
                      locale: BulkActionsPhrases.locale,
                    ),
                  ),
                ],
              },
            ),
            style: textTheme.bodyLarge,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 6),
            child: RecipientStatusBar(
              statuses: state.withPhone
                  .map((recipient) => recipient.status)
                  .sorted(
                    (a, b) => _groupOrder
                        .indexOf(a)
                        .compareTo(_groupOrder.indexOf(b)),
                  ),
            ),
          ),
          Text(
            key: MessageSummaryHeaderKeys.phoneCounts,
            '${withPhoneCount.inArabicDigits} '
            '${BulkActionsPhrases.haveAPhoneAgreeingWith(withPhoneCount)} · '
            '${state.withoutPhone.length.inArabicDigits} بدون رقم',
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
