import 'dart:async';

import 'package:church_admin/src/core/application/paginatable_stream/paginatable_stream.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/database_service.dart';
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
  late final DatabaseService _databaseService;
  late final PaginatableStreamBase<Meeting> _meetingsStream = _databaseService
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
  void initState() {
    super.initState();
    _databaseService = ref.read(databaseServiceProvider);
  }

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
            child: StreamBuilder<List<Meeting>>(
              stream: _meetingsStream,
              builder: (_, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('تعذر تحميل الاجتماعات'));
                }
                final loadedMeetings = snapshot.data;
                if (loadedMeetings == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final meetings = loadedMeetings
                    .where((meeting) => !meeting.isArchived)
                    .toList();

                if (meetings.isEmpty) {
                  return const Center(child: Text('لا توجد اجتماعات'));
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
