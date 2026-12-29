import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_message_bulk_action.dart';
import 'package:material_ui/material_ui.dart';

class SendWhatsappMessageBulkAction extends SendMessageBulkAction {
  @override
  String get key => 'whatsapp_message';

  @override
  String get label => t.bulkActions.actionLabels.whatsapp;

  @override
  Widget get icon => const WhatsappChannelLabels().icon;

  const SendWhatsappMessageBulkAction({
    required super.launcherService,
    required super.phoneNumberService,
    required super.smsComposerApi,
    required super.platform,
  });

  @override
  MessageChannel createChannel() => WhatsappMessageChannel(
    launcherService: launcherService,
    phoneNumberService: phoneNumberService,
  );

  @override
  MessageChannel createFallbackChannel() => createSmsChannel();
}
