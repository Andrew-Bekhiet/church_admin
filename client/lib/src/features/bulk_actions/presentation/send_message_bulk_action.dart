import 'package:church_admin/church_admin.dart';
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
          builder: (context) =>
              SendMessageScreen(persons: selected, action: this),
        ),
      );
}
