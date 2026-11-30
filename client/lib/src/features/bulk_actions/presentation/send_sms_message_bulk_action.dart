import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class SendSmsMessageBulkAction extends SendMessageBulkAction {
  final CurrentPlatformService _platform;

  @override
  String get key => 'sms_message';

  @override
  String get label => 'رسالة نصية';

  @override
  Widget get icon => const SmsChannelLabels().icon;

  const SendSmsMessageBulkAction({
    this._platform = const CurrentPlatformService(),
  });

  @override
  bool isApplicableToAnyOf(Iterable<Object?> items) {
    final canComposeSms = _platform.isAndroid || _platform.isIOS;

    return canComposeSms && super.isApplicableToAnyOf(items);
  }

  @override
  MessageChannel createChannel() => SmsMessageChannel(
    launcherService: LauncherService.I,
    phoneNumberService: PhoneNumberService.I,
    smsComposerApi: globalProviderContainer.read(smsComposerApiProvider),
    platform: _platform,
  );
}
