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
  late final MessageChannel _channel = widget.action.createChannel();
  late final MessageRunCubit _cubit = MessageRunCubit(
    persons: widget.persons,
    personsDAO: DatabaseService.I.persons,
    channel: _channel,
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
    final (
      :openChatLabel,
      :openFailedTitle,
      :openFailedReason,
    ) = switch (_channel) {
      WhatsappMessageChannel() => (
        openChatLabel: 'افتح المحادثة',
        openFailedTitle: 'تعذّر فتح واتساب',
        openFailedReason:
            'قد يكون واتساب غير مثبّت على الجهاز، أو الرقم غير مسجّل عليه.',
      ),
      SmsMessageChannel() => (
        openChatLabel: 'افتح الرسالة',
        openFailedTitle: 'تعذّر فتح الرسائل',
        openFailedReason:
            'لم نجد تطبيقًا للرسائل على هذا الجهاز، أو الرقم غير صالح.',
      ),
    };

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<MessageRunCubit, MessageRunState>(
        builder: (context, state) => switch (state) {
          final MessageRunSending sending => MessageQueueView(
            title: widget.action.label,
            channelIcon: widget.action.icon,
            openChatLabel: openChatLabel,
            openFailedTitle: openFailedTitle,
            openFailedReason: openFailedReason,
            state: sending,
          ),

          MessageRunLoading() => MessageRunLoadingView(
            title: widget.action.label,
            selectedCount: widget.persons.length,
          ),

          MessageRunLoadFailure() => MessageRunLoadFailureView(
            title: widget.action.label,
            selectedCount: widget.persons.length,
          ),

          final MessageRunComposing composing => MessageComposeView(
            title: widget.action.label,
            state: composing,
            templateController: _templateController,
          ),

          final MessageRunPassEnded passEnded => MessageSummaryView(
            openFailedTitle: openFailedTitle,
            state: passEnded,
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
