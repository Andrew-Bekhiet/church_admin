import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class SendSmsMessageBulkAction extends SendMessageBulkAction {
  final CurrentPlatformService _platform;

  @override
  String get key => 'sms_message';

  @override
  String get label => 'رسالة نصية';

  @override
  Widget get icon => const Icon(Symbols.sms);

  const SendSmsMessageBulkAction({
    this._platform = const CurrentPlatformService(),
  });

  @override
  bool isApplicableToAnyOf(Iterable<Object?> items) =>
      (_platform.isAndroid || _platform.isIOS) &&
      super.isApplicableToAnyOf(items);

  @override
  MessageChannel createChannel() => SmsMessageChannel(
    launcherService: LauncherService.I,
    phoneNumberService: PhoneNumberService.I,
    smsComposerApi: globalProviderContainer.read(smsComposerApiProvider),
    platform: _platform,
  );
}
