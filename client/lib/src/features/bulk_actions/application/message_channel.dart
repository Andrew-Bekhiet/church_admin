import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/launcher_service.dart';
import 'package:church_admin/src/core/services/sms_composer_api.g.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/chat_outcome.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/application/phone_number_service.dart';

sealed class MessageChannel {
  const MessageChannel();

  Future<ChatOutcome> openChat(PhoneContact contact, String message);

  Future<bool> canSendFromThisDevice();
}

final class WhatsappMessageChannel extends MessageChannel {
  final LauncherService _launcherService;
  final PhoneNumberService _phoneNumberService;

  const WhatsappMessageChannel({
    required this._launcherService,
    required this._phoneNumberService,
  });

  @override
  Future<ChatOutcome> openChat(
    PhoneContact contact,
    String message,
  ) async {
    final isOpened = await _launcherService.launchWhatsappChat(
      _phoneNumberService.formatInternational(contact.phone),
      text: message,
    );

    return isOpened ? ChatOutcome.opened : ChatOutcome.failedToOpen;
  }

  @override
  Future<bool> canSendFromThisDevice() async => true;
}

final class SmsMessageChannel extends MessageChannel {
  static bool isComposableOn(CurrentPlatformService platform) =>
      platform.isAndroid || platform.isIOS;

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
  Future<ChatOutcome> openChat(
    PhoneContact contact,
    String message,
  ) async {
    final phone = _phoneNumberService.formatInternational(contact.phone);

    if (_platform.isIOS) {
      return switch (await _smsComposerApi.composeSms(phone, message)) {
        SmsComposeResult.sent => ChatOutcome.sent,
        SmsComposeResult.cancelled ||
        SmsComposeResult.failed => ChatOutcome.notSent,
      };
    }

    final isOpened = await _launcherService.launchSMSChat(phone, text: message);

    return isOpened ? ChatOutcome.opened : ChatOutcome.failedToOpen;
  }

  @override
  Future<bool> canSendFromThisDevice() async {
    if (!isComposableOn(_platform)) return false;
    if (_platform.isIOS) return _smsComposerApi.canSendSms();

    return true;
  }
}
