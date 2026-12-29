import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/chat_outcome.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';

class MessageRunChannels {
  final MessageChannel main;
  final MessageChannel? fallback;
  final void Function(Object error, StackTrace stackTrace) logException;

  const MessageRunChannels({
    required this.main,
    required this.fallback,
    required this.logException,
  });

  Future<bool> canUseFallbackLoggingErrors() async {
    try {
      return await fallback?.canSendFromThisDevice() ?? false;
    } on Exception catch (error, stackTrace) {
      logException(error, stackTrace);

      return false;
    }
  }

  Future<ChatOutcome> tryOpenChatLoggingErrors(
    PhoneContact contact,
    String message, {
    required bool usesFallbackChannel,
  }) async {
    final channel = switch ((usesFallbackChannel, fallback)) {
      (true, final fallback?) => fallback,
      _ => main,
    };

    try {
      return await channel.openChat(contact, message);
    } on Exception catch (error, stackTrace) {
      logException(error, stackTrace);

      return ChatOutcome.failedToOpen;
    }
  }
}
