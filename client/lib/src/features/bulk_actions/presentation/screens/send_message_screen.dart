import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/services/database_service.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/person_message_fields.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_run_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_compose_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_queue_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_run_load_failure_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_run_loading_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_summary_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_message_bulk_action.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/message_templates/domain/models/message_template.dart';
import 'package:church_admin/src/features/message_templates/presentation/message_template_editing_controller.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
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
  late final MessageChannel? _fallbackChannel = widget.action
      .createFallbackChannel();
  late final MessageRunLabels _labels = MessageRunLabels(
    main: MessageChannelLabels.of(_channel),
    fallback: switch (_fallbackChannel) {
      final fallbackChannel? => MessageChannelLabels.of(fallbackChannel),
      null => null,
    },
  );
  late final MessageRunCubit _cubit = MessageRunCubit(
    persons: widget.persons,
    personsDAO: DatabaseService.I.persons,
    channel: _channel,
    fallbackChannel: _fallbackChannel,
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
        builder: (_, state) => switch (state) {
          final MessageRunSending sending => MessageQueueView(
            title: widget.action.label,
            labels: _labels,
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
            labels: _labels,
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
