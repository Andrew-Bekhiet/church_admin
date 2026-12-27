import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_message_bulk_action.dart';
import 'package:material_ui/material_ui.dart';

class SendSmsMessageBulkAction extends SendMessageBulkAction {
  @override
  String get key => 'sms_message';

  @override
  String get label => t.bulkActions.actionLabels.sms;

  @override
  Widget get icon => const SmsChannelLabels().icon;

  const SendSmsMessageBulkAction({
    required super.launcherService,
    required super.phoneNumberService,
    required super.smsComposerApi,
    required super.platform,
  });

  @override
  bool isApplicableToAnyOf(Iterable<Object?> items) =>
      SmsMessageChannel.isComposableOn(platform) &&
      super.isApplicableToAnyOf(items);

  @override
  MessageChannel createChannel() => createSmsChannel();
}
