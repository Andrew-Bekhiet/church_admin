import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/launcher_service.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/bulk_action.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/send_message_screen.dart';
import 'package:church_admin/src/features/data_entry/application/phone_number_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:material_ui/material_ui.dart';

abstract class SendMessageBulkAction extends BulkAction<Person> {
  final CurrentPlatformService platform;

  const SendMessageBulkAction({
    this.platform = const CurrentPlatformService(),
  });

  MessageChannel createChannel();

  MessageChannel? createFallbackChannel() => null;

  @protected
  SmsMessageChannel createSmsChannel() => SmsMessageChannel(
    launcherService: LauncherService.I,
    phoneNumberService: PhoneNumberService.I,
    smsComposerApi: globalProviderContainer.read(smsComposerApiProvider),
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
