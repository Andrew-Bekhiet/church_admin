import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons_dao.dart';
import 'package:church_admin/src/features/bulk_actions/application/chat_opening.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_channels.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/application/next_chat_countdown.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/chat_outcome.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/utils/recipients_with_phones.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/message_templates/domain/models/message_template.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MessageRunCubit extends Cubit<MessageRunState> {
  static const Duration nextChatDelay = Duration(seconds: 3);

  final Set<Person> _persons;
  final PersonsDAO _personsDAO;
  final MessageChannel _channel;
  final MessageChannel? _fallbackChannel;
  late final MessageRunChannels _runChannels = MessageRunChannels(
    main: _channel,
    fallback: _fallbackChannel,
    logException: _logException,
  );
  final AnalyticsService _analyticsService;
  final LoggingService _loggingService;
  final UserPreferencesService _userPreferencesService;
  final Map<String, Object> _latestPhoneRefetchByPersonId = {};

  int _passCount = 0;
  int _smsPassCount = 0;
  ChatOpening? _chatBeingOpened;
  late final NextChatCountdown _nextChatCountdown = NextChatCountdown(
    delay: nextChatDelay,
    onTick: _showSecondsBeforeNextChat,
    onFinish: _openNextChat,
  );

  MessageRunCubit({
    required this._persons,
    required this._personsDAO,
    required this._channel,
    required this._analyticsService,
    required this._loggingService,
    required this._userPreferencesService,
    this._fallbackChannel,
  }) : super(const MessageRunLoading());

  Future<void> load() async {
    emit(const MessageRunLoading());
    final canUseFallbackChannel = await _runChannels
        .canUseFallbackLoggingErrors();

    try {
      final fetched = await _personsDAO.personsPhoneContacts(
        personsIds: _persons.map((person) => person.id),
      );
      if (isClosed) return;

      emit(
        MessageRunComposing(
          recipients: _persons.map(Recipient.of).withPhonesFrom(fetched),
          opensNextChatOnReturn: false,
          canUseFallbackChannel: canUseFallbackChannel,
        ),
      );
    } on Exception catch (error, stackTrace) {
      _logException(error, stackTrace);
      if (isClosed) return;

      emit(MessageRunLoadFailure(error));
    }
  }

  void setOpensNextChatOnReturn({required bool isEnabled}) {
    if (!isEnabled) cancelNextChatCountdown();

    switch (state) {
      case final MessageRunComposing composing:
        emit(composing.copyWith(opensNextChatOnReturn: isEnabled));

      case final MessageRunSending sending:
        emit(sending.copyWith(opensNextChatOnReturn: isEnabled));

      case MessageRunLoading() ||
          MessageRunLoadFailure() ||
          MessageRunPassEnded():
        break;
    }
  }

  MessageTemplate withLastSentTextOr(MessageTemplate defaults) =>
      switch (_userPreferencesService.lastWhatsappMessageText) {
        final text? => MessageTemplate(text: text, fields: defaults.fields),
        null => defaults,
      };

  void saveTextAndStart(MessageTemplate template) {
    if (state case final MessageRunComposing composing) {
      unawaited(
        _userPreferencesService
            .setLastWhatsappMessageText(template.text)
            .catchError(_logException),
      );

      _startPass(composing.withMessagesFrom(template));
    }
  }

  void selectPhone(PhoneContact contact) {
    if (state
        case MessageRunSending(chatState: != CurrentChatState.open) &&
            final sending) {
      emit(
        sending
            .withCurrent(
              sending.current.copyWith(
                selectedPhone: contact,
                usesFallbackChannel: false,
              ),
            )
            .copyWith(chatState: CurrentChatState.unopened),
      );
    }
  }

  void editCurrentMessage(String message) {
    if (state
        case MessageRunSending(chatState: != CurrentChatState.open) &&
            final sending) {
      emit(sending.withCurrent(sending.current.withCustomizedMessage(message)));
    }
  }

  Future<void> openCurrentChat() async {
    cancelNextChatCountdown();
    if (state
        case MessageRunSending(
              current: Recipient(:final selectedPhone?),
            ) &&
            final sending) {
      final chat = ChatOpening(
        pass: _passCount,
        index: sending.currentIndex,
      );
      if (_chatBeingOpened == chat) return;

      final launchedMessage = sending.current.message;
      final launchedOnFallbackChannel = sending.current.usesFallbackChannel;
      final ChatOutcome result;

      _chatBeingOpened = chat;
      try {
        result = await _runChannels.tryOpenChatLoggingErrors(
          selectedPhone,
          launchedMessage,
          usesFallbackChannel: launchedOnFallbackChannel,
        );
      } finally {
        if (_chatBeingOpened == chat) _chatBeingOpened = null;
      }

      if (_sendingIfChatStillCurrent(chat, selectedPhone) case final latest?) {
        final afterOutcome = latest.afterChatOutcome(
          result,
          launchedMessage: launchedMessage,
          launchedOnFallbackChannel: launchedOnFallbackChannel,
        );
        emit(afterOutcome);
        _maybeStartNextChatCountdownAfterSend(result, afterOutcome);
      }
    }
  }

  Future<void> moveCurrentToFallbackAndOpenChat() async {
    if (_chatBeingOpened != null) return;
    if (state
        case MessageRunSending(
              canMoveCurrentToFallback: true,
              chatState: != CurrentChatState.open,
            ) &&
            final sending) {
      emit(
        sending.withCurrent(
          sending.current.copyWith(usesFallbackChannel: true),
        ),
      );
      await openCurrentChat();
    }
  }

  void maybeStartNextChatCountdownOnReturn() {
    if (state
        case MessageRunSending(
              chatState: CurrentChatState.open,
              opensNextChatOnReturn: true,
            ) &&
            final sending
        when sending.remainingAfterCurrent.isNotEmpty) {
      _nextChatCountdown.start();
    }
  }

  void confirmSentAndShowNext() {
    cancelNextChatCountdown();
    if (state
        case MessageRunSending(chatState: CurrentChatState.open) &&
            final sending) {
      emit(sending.nextRemainingOrPassEnded());
    }
  }

  void markNotSentAndShowNext() {
    cancelNextChatCountdown();
    if (state
        case MessageRunSending(chatState: CurrentChatState.open) &&
            final sending) {
      emit(
        sending
            .withCurrent(sending.current.asNotSentIfSent())
            .nextRemainingOrPassEnded(),
      );
    }
  }

  void cancelNextChatCountdown() {
    _nextChatCountdown.cancel();
    if (state
        case MessageRunSending(secondsBeforeNextChat: _?) && final sending) {
      emit(sending.copyWith(secondsBeforeNextChat: () => null));
    }
  }

  void skipCurrent() {
    cancelNextChatCountdown();
    if (state
        case MessageRunSending(chatState: != CurrentChatState.open) &&
            final sending) {
      emit(
        sending
            .withCurrent(sending.current.asSkippedUnlessOpenFailed())
            .nextRemainingOrPassEnded(),
      );
    }
  }

  void markNotSentIfSent(Person person) {
    if (state case final MessageRunPassEnded passEnded) {
      emit(passEnded.withNotSentIfSent(person));
    }
  }

  Future<void> refetchPhonesOf(Person person) async {
    final refetch = Object();
    _latestPhoneRefetchByPersonId[person.id] = refetch;

    try {
      final fetched = await _personsDAO.personsPhoneContacts(
        personsIds: [person.id],
      );
      final isSuperseded = !identical(
        _latestPhoneRefetchByPersonId[person.id],
        refetch,
      );
      if (isClosed || isSuperseded) return;

      if (state case final MessageRunPassEnded passEnded) {
        emit(passEnded.withPhonesFrom(fetched));
      }
    } on Exception catch (error, stackTrace) {
      _logException(error, stackTrace);
    }
  }

  void resumeWithNotSentOrOpenFailedOnFallback() {
    if (state
        case MessageRunPassEnded(canUseFallbackChannel: true) && final passEnded
        when passEnded.notSentOrOpenFailed.isNotEmpty) {
      _smsPassCount++;
      _startPass(passEnded.withNotSentOrOpenFailedOnFallback());
    }
  }

  void resume() {
    if (state case final MessageRunPassEnded passEnded) {
      _startPass(passEnded);
    }
  }

  void stop() {
    cancelNextChatCountdown();
    if (state case final MessageRunSending sending) {
      emit(sending.asPassEnded());
    }
  }

  void _startPass(MessageRunLoaded run) {
    _passCount++;
    emit(run.firstRemainingOrPassEnded(isResumedPass: _passCount > 1));
  }

  void _maybeStartNextChatCountdownAfterSend(
    ChatOutcome result,
    MessageRunLoaded afterOutcome,
  ) {
    if ((result, afterOutcome) case (
      ChatOutcome.sent,
      MessageRunSending(opensNextChatOnReturn: true),
    )) {
      _nextChatCountdown.start();
    }
  }

  void _showSecondsBeforeNextChat(int secondsLeft) {
    if (state case final MessageRunSending sending) {
      emit(sending.copyWith(secondsBeforeNextChat: () => secondsLeft));
    }
  }

  void _openNextChat() {
    if (state case final MessageRunSending sending) {
      final isCountingDownFromOpenChat =
          sending.chatState == CurrentChatState.open;
      if (isCountingDownFromOpenChat) confirmSentAndShowNext();
      unawaited(openCurrentChat());
    }
  }

  MessageRunSending? _sendingIfChatStillCurrent(
    ChatOpening chat,
    PhoneContact contact,
  ) => switch (state) {
    final MessageRunSending latest
        when !isClosed &&
            chat.isStillCurrentIn(latest, currentPass: _passCount) &&
            latest.current.selectedPhone == contact =>
      latest,
    _ => null,
  };

  void _logException(Object error, StackTrace stackTrace) => unawaited(
    _loggingService.exception(
      LogRecord(
        moduleName: '$MessageRunCubit',
        error: error,
        stackTrace: stackTrace,
      ),
    ),
  );

  @override
  Future<void> close() {
    _nextChatCountdown.cancel();
    final hasStartedAPass = _passCount > 0;
    if (state case final MessageRunLoaded run
        when !isClosed && hasStartedAPass) {
      _analyticsService.track(
        BulkMessageRunFinish(
          channel: _channel,
          run: run,
          passCount: _passCount,
          smsPassCount: _smsPassCount,
        ),
      );
    }

    return super.close();
  }
}
