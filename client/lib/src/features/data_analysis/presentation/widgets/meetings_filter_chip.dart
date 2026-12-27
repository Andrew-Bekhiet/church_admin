import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/data_analysis/presentation/widgets/person_meetings_picker.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:flutter/foundation.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';

class MeetingsFilterChip extends StatelessWidget {
  final List<Meeting> meetings;
  final List<Meeting> selected;
  final ValueChanged<List<Meeting>> onChanged;

  const MeetingsFilterChip({
    required this.meetings,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Symbols.groups, size: 18),
      label: Text(
        Translations.of(context).dataAnalysis.meetingsFilter
            .chip(selected: selected.length, total: meetings.length),
      ),
      onPressed: () => _openPicker(context),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final texts = Translations.of(context).dataAnalysis;
    final picked = BehaviorSubject<Set<Meeting>>.seeded(selected.toSet());

    final applied = await showModalBottomSheet<List<Meeting>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(
                texts.meetingsFilter.title,
                style: TextTheme.of(context).titleLarge,
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: PersonMeetingsPicker(
                  meetings: meetings,
                  selected: picked,
                  emptyText: texts.meetingsFilter.empty,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(picked.value.toList()),
                child: Text(texts.meetingsFilter.apply),
              ),
            ),
          ],
        ),
      ),
    );

    await picked.close();

    if (applied == null) return;

    _maybeTrackFilterApply(applied);
    onChanged(applied);
  }

  void _maybeTrackFilterApply(List<Meeting> applied) {
    if (setEquals(applied.toSet(), selected.toSet())) return;

    AnalyticsService.I.track(
      AnalysisMeetingsFilterApply(
        selectedMeetingCount: applied.length,
        totalMeetingCount: meetings.length,
      ),
    );
  }
}
