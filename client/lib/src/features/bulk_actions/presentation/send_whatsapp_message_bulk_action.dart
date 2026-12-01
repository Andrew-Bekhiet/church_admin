import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class SendWhatsappMessageBulkAction extends SendMessageBulkAction {
  @override
  String get key => 'whatsapp_message';

  @override
  String get label => 'رسالة واتساب';

  @override
  Widget get icon => const WhatsappChannelLabels().icon;

  const SendWhatsappMessageBulkAction({super.platform});

  @override
  MessageChannel createChannel() => WhatsappMessageChannel(
    launcherService: LauncherService.I,
    phoneNumberService: PhoneNumberService.I,
  );

  @override
  MessageChannel createFallbackChannel() => createSmsChannel();
}
