import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class SelectMeetingBottomSheet extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
              'تبديل الاجتماع',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: BlocProvider(
              create: (_) => SelectMeetingCubit(),
              child: BlocBuilder<SelectMeetingCubit, SelectMeetingState>(
                builder: (_, state) => switch (state) {
                  SelectMeetingLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  SelectMeetingLoadFailed() => const Center(
                    child: Text('تعذر تحميل الاجتماعات'),
                  ),
                  SelectMeetingLoaded(meetings: []) => const Center(
                    child: Text('لا توجد اجتماعات'),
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
