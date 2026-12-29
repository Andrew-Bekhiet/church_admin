import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/chat_outcome.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/utils/recipients_with_phones.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/message_templates/domain/models/message_template.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

sealed class MessageRunState with Equatable {
  @override
  List<Object?> get props => [];

  const MessageRunState();
}

final class MessageRunLoading extends MessageRunState {
  const MessageRunLoading();
}

final class MessageRunLoadFailure extends MessageRunState {
  final Object error;

  @override
  List<Object?> get props => [error];

  const MessageRunLoadFailure(this.error);
}

sealed class MessageRunLoaded extends MessageRunState {
  final List<Recipient> recipients;
  final bool opensNextChatOnReturn;
  final bool canUseFallbackChannel;

  Iterable<Recipient> get withPhone =>
      recipients.where((recipient) => recipient.hasPhone);

  Iterable<Recipient> get remaining =>
      recipients.where((recipient) => recipient.isRemaining);

  Iterable<Recipient> get withoutPhone =>
      recipients.whereNot((recipient) => recipient.hasPhone);

  Iterable<Recipient> get skipped => recipients.where(
    (recipient) => recipient.status == RecipientStatus.skipped,
  );

  Iterable<Recipient> get sent =>
      recipients.where((recipient) => recipient.status == RecipientStatus.sent);

  @override
  List<Object?> get props => [
    recipients,
    opensNextChatOnReturn,
    canUseFallbackChannel,
  ];

  const MessageRunLoaded({
    required this.recipients,
    required this.opensNextChatOnReturn,
    required this.canUseFallbackChannel,
  });

  MessageRunLoaded firstRemainingOrPassEnded({required bool isResumedPass}) =>
      MessageRunSending(
        recipients: recipients,
        passIndices: [
          for (final (index, recipient) in recipients.indexed)
            if (recipient.isRemaining) index,
        ],
        currentIndex: 0,
        isResumedPass: isResumedPass,
        opensNextChatOnReturn: opensNextChatOnReturn,
        canUseFallbackChannel: canUseFallbackChannel,
      ).nextRemainingOrPassEnded();
}

final class MessageRunComposing extends MessageRunLoaded {
  const MessageRunComposing({
    required super.recipients,
    required super.opensNextChatOnReturn,
    required super.canUseFallbackChannel,
  });

  MessageRunComposing copyWith({
    List<Recipient>? recipients,
    bool? opensNextChatOnReturn,
  }) => MessageRunComposing(
    recipients: recipients ?? this.recipients,
    opensNextChatOnReturn: opensNextChatOnReturn ?? this.opensNextChatOnReturn,
    canUseFallbackChannel: canUseFallbackChannel,
  );

  MessageRunComposing withMessagesFrom(MessageTemplate template) => copyWith(
    recipients: [
      for (final recipient in recipients) recipient.withMessageFrom(template),
    ],
  );
}

final class MessageRunSending extends MessageRunLoaded {
  final List<int> passIndices;
  final bool isResumedPass;
  final int currentIndex;
  final CurrentChatState chatState;
  final int? secondsBeforeNextChat;

  Recipient get current => recipients[currentIndex];

  List<Recipient> get passRecipients => [
    for (final index in passIndices) recipients[index],
  ];

  int get currentIndexInPass => passIndices.indexOf(currentIndex);

  Iterable<Recipient> get remainingAfterCurrent => recipients
      .skip(currentIndex + 1)
      .where((recipient) => recipient.isRemaining);

  bool get canMoveCurrentToFallback =>
      canUseFallbackChannel && !current.usesFallbackChannel;

  @override
  List<Object?> get props => [
    ...super.props,
    passIndices,
    isResumedPass,
    currentIndex,
    chatState,
    secondsBeforeNextChat,
  ];

  const MessageRunSending({
    required this.passIndices,
    required this.currentIndex,
    required super.recipients,
    required super.opensNextChatOnReturn,
    required super.canUseFallbackChannel,
    this.isResumedPass = false,
    this.chatState = CurrentChatState.unopened,
    this.secondsBeforeNextChat,
  });

  MessageRunSending copyWith({
    List<Recipient>? recipients,
    int? currentIndex,
    bool? opensNextChatOnReturn,
    CurrentChatState? chatState,
    int? Function()? secondsBeforeNextChat,
  }) => MessageRunSending(
    recipients: recipients ?? this.recipients,
    passIndices: passIndices,
    isResumedPass: isResumedPass,
    currentIndex: currentIndex ?? this.currentIndex,
    opensNextChatOnReturn: opensNextChatOnReturn ?? this.opensNextChatOnReturn,
    canUseFallbackChannel: canUseFallbackChannel,
    chatState: chatState ?? this.chatState,
    secondsBeforeNextChat: secondsBeforeNextChat != null
        ? secondsBeforeNextChat()
        : this.secondsBeforeNextChat,
  );

  MessageRunSending withCurrent(Recipient current) => copyWith(
    recipients: recipients
        .mapIndexed(
          (index, recipient) => index == currentIndex ? current : recipient,
        )
        .toList(),
  );

  MessageRunLoaded nextRemainingOrPassEnded() {
    final nextIndex = recipients.indexWhere(
      (recipient) => recipient.isRemaining,
    );
    final hasNoneRemaining = nextIndex == -1;

    return hasNoneRemaining
        ? asPassEnded()
        : copyWith(
            currentIndex: nextIndex,
            chatState: CurrentChatState.unopened,
          );
  }

  MessageRunLoaded afterChatOutcome(
    ChatOutcome outcome, {
    required String launchedMessage,
    required bool launchedOnFallbackChannel,
  }) {
    final onLaunchedChannel = current.copyWith(
      usesFallbackChannel: launchedOnFallbackChannel,
    );
    final launched = onLaunchedChannel.copyWith(message: launchedMessage);

    return switch (outcome) {
      ChatOutcome.opened => withCurrent(
        launched.asSent(),
      ).copyWith(chatState: CurrentChatState.open),

      ChatOutcome.sent => withCurrent(
        launched.asSent(),
      ).nextRemainingOrPassEnded(),

      ChatOutcome.notSent => withCurrent(
        launched.asNotSent(),
      ).nextRemainingOrPassEnded(),

      ChatOutcome.failedToOpen => withCurrent(
        onLaunchedChannel.asOpenFailed(),
      ).copyWith(chatState: CurrentChatState.failedToOpen),
    };
  }

  MessageRunPassEnded asPassEnded() => MessageRunPassEnded(
    recipients: recipients,
    opensNextChatOnReturn: opensNextChatOnReturn,
    canUseFallbackChannel: canUseFallbackChannel,
  );
}

final class MessageRunPassEnded extends MessageRunLoaded {
  bool get hasRemaining => remaining.isNotEmpty;

  Iterable<Recipient> get notSentOrOpenFailed =>
      recipients.where((recipient) => recipient.isNotSentOrOpenFailed);

  const MessageRunPassEnded({
    required super.recipients,
    required super.opensNextChatOnReturn,
    required super.canUseFallbackChannel,
  });

  MessageRunPassEnded copyWith({List<Recipient>? recipients}) =>
      MessageRunPassEnded(
        recipients: recipients ?? this.recipients,
        opensNextChatOnReturn: opensNextChatOnReturn,
        canUseFallbackChannel: canUseFallbackChannel,
      );

  MessageRunPassEnded withPhonesFrom(Iterable<Person> fetched) =>
      copyWith(recipients: recipients.withPhonesFrom(fetched));

  MessageRunPassEnded withNotSentOrOpenFailedOnFallback() => copyWith(
    recipients: [
      for (final recipient in recipients)
        if (recipient.isNotSentOrOpenFailed)
          recipient.copyWith(
            status: RecipientStatus.pending,
            usesFallbackChannel: true,
          )
        else
          recipient,
    ],
  );

  MessageRunPassEnded withNotSentIfSent(Person person) => copyWith(
    recipients: recipients
        .map(
          (recipient) => recipient.person.id == person.id
              ? recipient.asNotSentIfSent()
              : recipient,
        )
        .toList(),
  );
}
