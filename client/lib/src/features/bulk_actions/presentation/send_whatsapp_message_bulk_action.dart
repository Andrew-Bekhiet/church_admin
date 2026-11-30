import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class SendWhatsappMessageBulkAction extends SendMessageBulkAction {
  @override
  final SendMessageBulkAction? fallback;

  @override
  String get key => 'whatsapp_message';

  @override
  String get label => 'رسالة واتساب';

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
  String get sendInsteadLabel => 'أرسلها على واتساب';

  @override
  String get reachedByLabel => 'بواتساب';

  const SendWhatsappMessageBulkAction({
    this.fallback = const SendSmsMessageBulkAction(),
  });

  @override
  MessageChannel createChannel() => WhatsappMessageChannel(
    launcherService: LauncherService.I,
    phoneNumberService: PhoneNumberService.I,
  );
}
