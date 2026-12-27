import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

sealed class MessageChannelLabels {
  Widget get icon;

  String get openChatLabel;

  String get openFailedTitle;

  String get openFailedReason;

  String? get sendInsteadLabel;

  String? get reachedByLabel;

  const MessageChannelLabels();

  factory MessageChannelLabels.of(MessageChannel channel) => switch (channel) {
    WhatsappMessageChannel() => const WhatsappChannelLabels(),
    SmsMessageChannel() => const SmsChannelLabels(),
  };

  String? retryLabel(int count);
}

final class WhatsappChannelLabels extends MessageChannelLabels {
  @override
  Widget get icon => const ImageIcon(AssetImage('assets/whatsapp.png'));

  @override
  String get openChatLabel => t.bulkActions.whatsappChannel.openChat;

  @override
  String get openFailedTitle => t.bulkActions.whatsappChannel.openFailedTitle;

  @override
  String get openFailedReason => t.bulkActions.whatsappChannel.openFailedReason;

  @override
  String? get sendInsteadLabel => null;

  @override
  String? get reachedByLabel => null;

  const WhatsappChannelLabels();

  @override
  String? retryLabel(int count) => null;
}

final class SmsChannelLabels extends MessageChannelLabels {
  @override
  Widget get icon => const Icon(Symbols.sms);

  @override
  String get openChatLabel => t.bulkActions.smsChannel.openChat;

  @override
  String get openFailedTitle => t.bulkActions.smsChannel.openFailedTitle;

  @override
  String get openFailedReason => t.bulkActions.smsChannel.openFailedReason;

  @override
  String get sendInsteadLabel => t.bulkActions.smsChannel.sendInstead;

  @override
  String get reachedByLabel => t.bulkActions.smsChannel.reachedBy;

  const SmsChannelLabels();

  @override
  String retryLabel(int count) =>
      t.bulkActions.smsChannel.retry(count: count.inArabicDigits);
}
