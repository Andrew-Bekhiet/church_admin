import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class SendMessageScreen extends StatefulWidget {
  static final MessageTemplate defaultTemplate = MessageTemplate(
    text:
        'كل سنة وانت طيب يا '
        '${MessageTemplate.tokenOf(PersonMessageFields.firstName)} 🎂',
    fields: [PersonMessageFields.firstName],
  );

  final Set<Person> persons;
  final SendMessageBulkAction action;

  const SendMessageScreen({
    required this.persons,
    required this.action,
    super.key,
  });

  @override
  State<SendMessageScreen> createState() => _SendMessageScreenState();
}

class _SendMessageScreenState extends State<SendMessageScreen> {
  late final MessageRunCubit _cubit = MessageRunCubit(
    persons: widget.persons,
    personsDAO: DatabaseService.I.persons,
    channel: widget.action.createChannel(),
    analyticsService: AnalyticsService.I,
    loggingService: LoggingService.I,
    userPreferencesService: UserPreferencesService.I,
  );

  late final MessageTemplateEditingController _templateController =
      MessageTemplateEditingController(
        template: _cubit.withLastSentTextOr(
          SendMessageScreen.defaultTemplate,
        ),
      );

  late final AppLifecycleListener _appLifecycleListener;

  @override
  void initState() {
    super.initState();

    _appLifecycleListener = AppLifecycleListener(
      onShow: _cubit.maybeStartNextChatCountdownOnReturn,
      onHide: _cubit.cancelNextChatCountdown,
    );
    unawaited(_cubit.load());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<MessageRunCubit, MessageRunState>(
        builder: (context, state) => switch (state) {
          final MessageRunSending sending => MessageQueueView(
            title: widget.action.label,
            channelIcon: widget.action.icon,
            state: sending,
            onStop: _cubit.stop,
            onOpensNextChatOnReturnChanged: (isEnabled) =>
                _cubit.setOpensNextChatOnReturn(isEnabled: isEnabled),
            onSelectPhone:
                _cubit.selectPhoneIfCurrentRecipientsUnlessChatOpened,
            onEditMessage: _cubit.editCurrentMessageUnlessChatOpened,
            onOpenChat: () => unawaited(_cubit.openCurrentChat()),
            onSkip: _cubit.skipCurrentUnlessChatOpened,
            onConfirmSent: _cubit.confirmSentAndShowNextOrEndPassIfChatOpened,
            onMarkNotSent: _cubit.markNotSentAndShowNextOrEndPassIfChatOpened,
            onCancelNextChatCountdown: _cubit.cancelNextChatCountdown,
          ),

          MessageRunLoading() => Scaffold(
            appBar: AppBar(title: Text(widget.action.label)),
            body: const Center(child: CircularProgressIndicator()),
          ),

          MessageRunLoadFailure() => Scaffold(
            appBar: AppBar(title: Text(widget.action.label)),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  const Text('تعذر تحميل أرقام الهواتف'),
                  FilledButton(
                    onPressed: () => unawaited(_cubit.load()),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          ),

          final MessageRunComposing composing => Scaffold(
            appBar: AppBar(title: Text(widget.action.label)),
            body: MessageComposeView(
              state: composing,
              templateController: _templateController,
            ),
          ),

          final MessageRunPassEnded passEnded => Scaffold(
            appBar: AppBar(title: Text(widget.action.label)),
            body: MessageSummaryView(
              state: passEnded,
              onResume: _cubit.resume,
              onMarkNotSent: _cubit.markNotSentIfSent,
            ),
          ),
        },
      ),
    );
  }

  @override
  void dispose() {
    _appLifecycleListener.dispose();
    _templateController.dispose();
    unawaited(_cubit.close());

    super.dispose();
  }
}
