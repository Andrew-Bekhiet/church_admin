import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/application/select_meeting_cubit.dart';
import 'package:church_admin/src/features/attendance/application/select_meeting_state.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_list_tile.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SelectMeetingBottomSheet extends ConsumerWidget {
  static Future<Meeting?> show(
    BuildContext context, {
    required Meeting currentMeeting,
  }) {
    return showModalBottomSheet<Meeting>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => SelectMeetingBottomSheet(currentMeeting: currentMeeting),
    );
  }

  final Meeting currentMeeting;

  const SelectMeetingBottomSheet({required this.currentMeeting, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).attendance.meetingPicker;
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (_, scrollController) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(
              texts.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: BlocProvider(
              create: (_) => SelectMeetingCubit(
                meetingsDao: ref.read(databaseServiceProvider).meetings,
                loggingService: LoggingService.I,
              ),
              child: BlocBuilder<SelectMeetingCubit, SelectMeetingState>(
                builder: (_, state) => switch (state) {
                  SelectMeetingLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  SelectMeetingLoadFailed() => Center(
                    child: Text(texts.loadFailed),
                  ),
                  SelectMeetingLoaded(meetings: []) => Center(
                    child: Text(texts.empty),
                  ),
                  SelectMeetingLoaded(:final meetings) => ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: meetings.length,
                    itemBuilder: (context, index) {
                      final meeting = meetings[index];

                      return MeetingListTile(
                        key: SelectMeetingBottomSheetKeys.meetingFor(
                          meeting.id,
                        ),
                        meeting: meeting,
                        selected: meeting.id == currentMeeting.id,
                        onTap: () => Navigator.of(context).pop(meeting),
                      );
                    },
                  ),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class SelectMeetingBottomSheetKeys extends WidgetKeys {
  static Key meetingFor(String meetingId) =>
      ValueKey((SelectMeetingBottomSheetKeys, #meetingFor, meetingId));
}
