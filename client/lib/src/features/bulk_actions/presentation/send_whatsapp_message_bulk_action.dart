import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class SendWhatsappMessageBulkAction extends SendMessageBulkAction {
  final CurrentPlatformService _platform;

  @override
  String get key => 'whatsapp_message';

  @override
  String get label => 'رسالة واتساب';

  @override
  Widget get icon => const WhatsappChannelLabels().icon;

  const SendWhatsappMessageBulkAction({
    this._platform = const CurrentPlatformService(),
  });

  @override
  MessageChannel createChannel() => WhatsappMessageChannel(
    launcherService: LauncherService.I,
    phoneNumberService: PhoneNumberService.I,
  );

  @override
  MessageChannel createFallbackChannel() => SmsMessageChannel(
    launcherService: LauncherService.I,
    phoneNumberService: PhoneNumberService.I,
    smsComposerApi: globalProviderContainer.read(smsComposerApiProvider),
    platform: _platform,
  );
}
