import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class SendSmsMessageBulkAction extends SendMessageBulkAction {
  @override
  String get key => 'sms_message';

  @override
  String get label => 'رسالة نصية';

  @override
  Widget get icon => const SmsChannelLabels().icon;

  const SendSmsMessageBulkAction({super.platform});

  @override
  bool isApplicableToAnyOf(Iterable<Object?> items) {
    final canComposeSms = platform.isAndroid || platform.isIOS;

    return canComposeSms && super.isApplicableToAnyOf(items);
  }

  @override
  MessageChannel createChannel() => createSmsChannel();
}
