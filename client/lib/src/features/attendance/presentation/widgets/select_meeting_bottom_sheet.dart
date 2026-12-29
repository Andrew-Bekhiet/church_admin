import 'dart:async';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/database_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/order_by.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_list_tile.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SelectMeetingBottomSheet extends ConsumerStatefulWidget {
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
  ConsumerState<SelectMeetingBottomSheet> createState() =>
      _SelectMeetingBottomSheetState();
}

class _SelectMeetingBottomSheetState
    extends ConsumerState<SelectMeetingBottomSheet> {
  late final PaginatableStreamBase<Meeting> _meetingsStream = ref
      .read(databaseServiceProvider)
      .meetings
      .streamAll(
        orderBy: Stream.value([
          OrderBy(field: MeetingFields().serviceStudyYear),
          OrderBy(
            field: MeetingFields().service.redirectTo(ServiceFields().name),
          ),
          OrderBy(
            field: MeetingFields().group.redirectTo(GroupFields().name),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendance;
    final theme = Theme.of(context);
    final meetingsStream = _meetingsStream;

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
              texts.meetingPicker.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Meeting>>(
              stream: meetingsStream,
              builder: (_, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(texts.meetingPicker.loadFailed));
                }
                final loadedMeetings = snapshot.data;
                if (loadedMeetings == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final meetings = loadedMeetings
                    .where((meeting) => !meeting.isArchived)
                    .toList();

                if (meetings.isEmpty) {
                  return Center(child: Text(texts.meetingPicker.empty));
                }

                return ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: meetings.length,
                  itemBuilder: (context, index) {
                    final meeting = meetings[index];

                    return MeetingListTile(
                      key: SelectMeetingBottomSheetKeys.meeting(meeting.id),
                      meeting: meeting,
                      selected: meeting.id == widget.currentMeeting.id,
                      onTap: () => Navigator.of(context).pop(meeting),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_meetingsStream.dispose());
    super.dispose();
  }
}

abstract final class SelectMeetingBottomSheetKeys extends WidgetKeys {
  static Key meeting(String meetingId) =>
      ValueKey((SelectMeetingBottomSheetKeys, #meeting, meetingId));
}
