import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_summary_tile.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsBarList extends StatelessWidget {
  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(horizontal: 20);

  final List<Meeting> active;
  final List<Meeting> archived;
  final VoidCallback onOpenArchived;
  final ValueChanged<Meeting> onMeetingTap;
  final VoidCallback? onAddMeeting;

  const MeetingsBarList({
    required this.active,
    required this.archived,
    required this.onOpenArchived,
    required this.onMeetingTap,
    required this.onAddMeeting,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final onSurface = ColorScheme.of(context).onSurface;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(indent: 0, endIndent: 0),
        for (final (index, meeting) in active.indexed) ...[
          if (index > 0) const Divider(),
          MeetingSummaryTile(
            key: MeetingSummaryTileKeys.selfFor(meeting.id),
            meeting: meeting,
            onTap: () => onMeetingTap(meeting),
          ),
        ],
        if (onAddMeeting != null) ...[
          if (active.isNotEmpty) const Divider(),
          ListTile(
            key: MeetingsBarListKeys.addButton,
            contentPadding: _tilePadding,
            leading: const Icon(Symbols.add),
            title: Text(
              Translations.of(context).meetings.meetingsBar.add,
              style: TextTheme.of(context).titleMedium,
            ),
            onTap: onAddMeeting,
          ),
        ],
        if (archived.isNotEmpty) ...[
          if (active.isNotEmpty || onAddMeeting != null) const Divider(),
          ExpansionTile(
            key: const PageStorageKey(MeetingsBarList),
            onExpansionChanged: (isExpanded) {
              if (isExpanded) onOpenArchived();
            },
            shape: const Border(),
            collapsedShape: const Border(),
            tilePadding: _tilePadding,
            textColor: onSurface,
            iconColor: onSurface,
            leading: const Icon(Symbols.inventory_2),
            title: Text(
              Translations.of(context).meetings.meetingsBar
                  .archivedCount(count: archived.length),
              key: MeetingsBarListKeys.archivedHeader,
              style: TextTheme.of(context).titleMedium,
            ),
            children: [
              for (final meeting in archived) ...[
                const Divider(),
                MeetingSummaryTile(
                  key: MeetingSummaryTileKeys.selfFor(meeting.id),
                  meeting: meeting,
                  onTap: () => onMeetingTap(meeting),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

abstract final class MeetingsBarListKeys extends WidgetKeys {
  static const Key addButton = ValueKey((MeetingsBarListKeys, #addButton));
  static const Key archivedHeader = ValueKey((
    MeetingsBarListKeys,
    #archivedHeader,
  ));
}
