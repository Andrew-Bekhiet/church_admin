import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/load_failed_view.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/meetings/application/meeting_actions_cubit.dart';
import 'package:church_admin/src/features/meetings/application/view_meeting_cubit.dart';
import 'package:church_admin/src/features/meetings/application/view_meeting_state.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_edit_rights.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_meeting_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewMeetingScreen extends ConsumerWidget {
  final String id;
  final Meeting? meeting;

  const ViewMeetingScreen({required this.id, this.meeting, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).meetings.viewMeeting;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ViewMeetingCubit(
            meetingId: id,
            meetings: ref.read(databaseServiceProvider).meetings,
            loggingService: LoggingService.I,
            meeting: meeting,
          ),
        ),
        BlocProvider(
          create: (_) => MeetingActionsCubit(
            meetings: ref.read(databaseServiceProvider).meetings,
            services: ref.read(databaseServiceProvider).services,
            groups: ref.read(databaseServiceProvider).groups,
            analyticsService: AnalyticsService.I,
          ),
        ),
      ],
      child: BlocBuilder<ViewMeetingCubit, ViewMeetingState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(texts.title),
            actions: [
              if (state case ViewMeetingShown(:final meeting)
                  when !meeting.isArchived &&
                      MeetingEditRights.of(
                        ref.read(authBlocProvider).currentUserData,
                      ).mayEdit(meeting))
                IconButton(
                  key: ViewMeetingScreenKeys.editButton,
                  tooltip: texts.edit,
                  onPressed: () => unawaited(
                    EditMeetingRoute(
                      intent: UpdateMeeting(meeting: meeting),
                    ).push(context),
                  ),
                  icon: const Icon(Symbols.edit),
                ),
            ],
          ),
          body: switch (state) {
            ViewMeetingLoading() => const Center(
              child: CircularProgressIndicator(
                key: ViewMeetingScreenKeys.loading,
              ),
            ),

            ViewMeetingShown(:final meeting) => ViewMeetingView(
              meeting: meeting,
            ),

            ViewMeetingNotFound() => Center(
              child: Text(
                texts.notFound,
                key: ViewMeetingScreenKeys.notFound,
              ),
            ),

            ViewMeetingLoadFailed() => LoadFailedView(
              message: texts.loadFailed,
              onRetry: context.read<ViewMeetingCubit>().retryFailedLoad,
            ),
          },
        ),
      ),
    );
  }
}

abstract final class ViewMeetingScreenKeys extends WidgetKeys {
  static const Key editButton = ValueKey((ViewMeetingScreenKeys, #editButton));
  static const Key loading = ValueKey((ViewMeetingScreenKeys, #loading));
  static const Key notFound = ValueKey((ViewMeetingScreenKeys, #notFound));
}
