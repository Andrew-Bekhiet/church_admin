import 'package:church_admin/src/core/services/launcher_service.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_message_bulk_action.dart';
import 'package:church_admin/src/features/data_entry/application/phone_number_service.dart';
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
