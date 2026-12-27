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
  String get openChatLabel => 'افتح المحادثة';

  @override
  String get openFailedTitle => 'تعذّر فتح واتساب';

  @override
  String get openFailedReason =>
      'قد يكون واتساب غير مثبّت على الجهاز، أو الرقم غير مسجّل عليه.';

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
  String get openChatLabel => 'افتح الرسالة';

  @override
  String get openFailedTitle => 'تعذّر فتح الرسائل';

  @override
  String get openFailedReason =>
      'لم نجد تطبيقًا للرسائل على هذا الجهاز، أو الرقم غير صالح.';

  @override
  String get sendInsteadLabel => 'أرسلها رسالة نصية';

  @override
  String get reachedByLabel => 'برسالة نصية';

  const SmsChannelLabels();

  @override
  String retryLabel(int count) => 'أرسل رسالة نصية لـ${count.inArabicDigits}';
}
