import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MessageRunCubit extends Cubit<MessageRunState> {
  static const Duration nextChatDelay = Duration(seconds: 3);
  static const Duration _countdownTick = Duration(seconds: 1);

  final Set<Person> _persons;
  final PersonsDAO _personsDAO;
  final MessageChannel _channel;
  final AnalyticsService _analyticsService;
  final LoggingService _loggingService;
  final UserPreferencesService _userPreferencesService;
  final Map<String, Object> _latestPhoneRefetchByPersonId = {};

  int _passCount = 0;
  ChatOpening? _chatBeingOpened;
  Timer? _nextChatCountdown;

  MessageRunCubit({
    required this._persons,
    required this._personsDAO,
    required this._channel,
    required this._analyticsService,
    required this._loggingService,
    required this._userPreferencesService,
  }) : super(const MessageRunLoading());

  Future<void> load() async {
    emit(const MessageRunLoading());

    try {
      final fetched = await _personsDAO.personsPhoneContacts(
        personsIds: _persons.map((person) => person.id),
      );
      if (isClosed) return;

      final fetchedById = {
        for (final person in fetched) person.id: person,
      };

      emit(
        MessageRunComposing(
          recipients: _persons.map(
            (person) {
              final recipient = Recipient.of(person);
              final fetchedPerson = fetchedById[person.id];

              return fetchedPerson == null
                  ? recipient
                  : recipient.withPhonesOf(fetchedPerson);
            },
          ).toList(),
          opensNextChatOnReturn: false,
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
        emit(
          MessageRunComposing(
            recipients: composing.recipients,
            opensNextChatOnReturn: isEnabled,
          ),
        );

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
            .withCurrent(sending.current.copyWith(selectedPhone: contact))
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
      final ChatOutcome result;

      _chatBeingOpened = chat;
      try {
        result = await _tryOpenChatLoggingErrors(
          selectedPhone,
          launchedMessage,
        );
      } finally {
        if (_chatBeingOpened == chat) _chatBeingOpened = null;
      }

      if (_sendingIfChatStillCurrent(chat, selectedPhone) case final latest?) {
        _applyChatOutcome(
          latest,
          result: result,
          launchedMessage: launchedMessage,
        );
      }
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
      _startNextChatCountdown(sending);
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
    _nextChatCountdown?.cancel();
    _nextChatCountdown = null;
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

  void _startNextChatCountdown(MessageRunSending sending) {
    _nextChatCountdown?.cancel();
    emit(
      sending.copyWith(secondsBeforeNextChat: () => nextChatDelay.inSeconds),
    );
    _nextChatCountdown = Timer.periodic(
      _countdownTick,
      (_) => _tickNextChatCountdown(),
    );
  }

  void _tickNextChatCountdown() {
    if (state
        case MessageRunSending(:final secondsBeforeNextChat?) &&
            final sending) {
      final secondsLeft = secondsBeforeNextChat - 1;
      if (secondsLeft > 0) {
        emit(sending.copyWith(secondsBeforeNextChat: () => secondsLeft));

        return;
      }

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

  Future<ChatOutcome> _tryOpenChatLoggingErrors(
    PhoneContact contact,
    String message,
  ) async {
    try {
      return await _channel.openChat(contact, message);
    } on Exception catch (error, stackTrace) {
      _logException(error, stackTrace);

      return ChatOutcome.failedToOpen;
    }
  }

  void _applyChatOutcome(
    MessageRunSending sending, {
    required ChatOutcome result,
    required String launchedMessage,
  }) {
    final launched = sending.current.copyWith(message: launchedMessage);

    switch (result) {
      case ChatOutcome.opened:
        emit(
          sending
              .withCurrent(launched.asSent())
              .copyWith(chatState: CurrentChatState.open),
        );

      case ChatOutcome.sent:
        _nextOrPassEndedMaybeCountingDown(
          sending.withCurrent(launched.asSent()),
        );

      case ChatOutcome.notSent:
        emit(
          sending.withCurrent(launched.asNotSent()).nextRemainingOrPassEnded(),
        );

      case ChatOutcome.failedToOpen:
        emit(
          sending
              .withCurrent(sending.current.asOpenFailed())
              .copyWith(chatState: CurrentChatState.failedToOpen),
        );
    }
  }

  void _nextOrPassEndedMaybeCountingDown(MessageRunSending sending) {
    final next = sending.nextRemainingOrPassEnded();
    emit(next);
    if (next
        case MessageRunSending(opensNextChatOnReturn: true) &&
            final nextSending) {
      _startNextChatCountdown(nextSending);
    }
  }

  @override
  Future<void> close() {
    _nextChatCountdown?.cancel();
    final hasStartedAPass = _passCount > 0;
    if (state case final MessageRunLoaded run
        when !isClosed && hasStartedAPass) {
      _analyticsService.track(
        BulkMessageRunFinish(
          channel: _channel,
          run: run,
          passCount: _passCount,
        ),
      );
    }

    return super.close();
  }
}
