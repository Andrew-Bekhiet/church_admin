import 'package:church_admin/church_admin.dart';

sealed class MessageChannel {
  const MessageChannel();

  Future<ChatOpeningResult> openChat(PhoneContact contact, String message);
}

final class WhatsappMessageChannel extends MessageChannel {
  final LauncherService _launcherService;
  final PhoneNumberService _phoneNumberService;

  const WhatsappMessageChannel({
    required this._launcherService,
    required this._phoneNumberService,
  });

  @override
  Future<ChatOpeningResult> openChat(
    PhoneContact contact,
    String message,
  ) async {
    final isOpened = await _launcherService.launchWhatsappChat(
      _phoneNumberService.formatInternational(contact.phone),
      text: message,
    );

    return isOpened ? ChatOpeningResult.opened : ChatOpeningResult.failedToOpen;
  }
}

final class SmsMessageChannel extends MessageChannel {
  final LauncherService _launcherService;
  final PhoneNumberService _phoneNumberService;
  final SmsComposerApi _smsComposerApi;
  final CurrentPlatformService _platform;

  const SmsMessageChannel({
    required this._launcherService,
    required this._phoneNumberService,
    required this._smsComposerApi,
    required this._platform,
  });

  @override
  Future<ChatOpeningResult> openChat(
    PhoneContact contact,
    String message,
  ) async {
    final phone = _phoneNumberService.formatInternational(contact.phone);

    if (_platform.isIOS) {
      return switch (await _smsComposerApi.composeSms(phone, message)) {
        SmsComposeResult.sent => ChatOpeningResult.sent,
        SmsComposeResult.cancelled ||
        SmsComposeResult.failed => ChatOpeningResult.notSent,
      };
    }

    final isOpened = await _launcherService.launchSMSChat(phone, text: message);

    return isOpened ? ChatOpeningResult.opened : ChatOpeningResult.failedToOpen;
  }
}
