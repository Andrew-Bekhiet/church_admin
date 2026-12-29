import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/launcher_service.dart';
import 'package:church_admin/src/core/services/phone_number_service.dart';
import 'package:church_admin/src/core/services/sms_composer_api.g.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/send_message_screen.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:material_ui/material_ui.dart';

abstract class SendMessageBulkAction extends BulkAction<Person> {
  final LauncherService launcherService;
  final PhoneNumberService phoneNumberService;
  final SmsComposerApi _smsComposerApi;
  final CurrentPlatformService platform;

  const SendMessageBulkAction({
    required this.launcherService,
    required this.phoneNumberService,
    required this._smsComposerApi,
    required this.platform,
  });

  MessageChannel createChannel();

  MessageChannel? createFallbackChannel() => null;

  @protected
  SmsMessageChannel createSmsChannel() => SmsMessageChannel(
    launcherService: launcherService,
    phoneNumberService: phoneNumberService,
    smsComposerApi: _smsComposerApi,
    platform: platform,
  );

  @override
  Future<void> run(BuildContext context, Set<Person> selected) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SendMessageScreen(persons: selected, action: this),
        ),
      );
}
