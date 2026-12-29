import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/load_failed_view.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/meetings/application/view_meeting_cubit.dart';
import 'package:church_admin/src/features/meetings/application/view_meeting_state.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_meeting_details.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ViewMeetingScreen extends ConsumerWidget {
  final String id;
  final Meeting? meeting;

  const ViewMeetingScreen({required this.id, this.meeting, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).meetings.viewMeeting;

    return BlocProvider(
      create: (_) => ViewMeetingCubit(
        meetingId: id,
        meetings: ref.read(databaseServiceProvider).meetings,
        loggingService: LoggingService.I,
        meeting: meeting,
      ),
      child: Scaffold(
        appBar: AppBar(title: Text(texts.title)),
        body: BlocBuilder<ViewMeetingCubit, ViewMeetingState>(
          builder: (context, state) => switch (state) {
            ViewMeetingLoading() => const Center(
              child: CircularProgressIndicator(
                key: ViewMeetingScreenKeys.loading,
              ),
            ),

            ViewMeetingShown(:final meeting) => ViewMeetingDetails(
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
  static const Key loading = ValueKey((ViewMeetingScreenKeys, #loading));
  static const Key notFound = ValueKey((ViewMeetingScreenKeys, #notFound));
}
