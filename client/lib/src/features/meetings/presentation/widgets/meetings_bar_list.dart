import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsBarList extends StatelessWidget {
  static const EdgeInsets _tilePadding = EdgeInsets.symmetric(horizontal: 20);

  final List<Meeting> active;
  final List<Meeting> archived;
  final ValueChanged<Meeting> onMeetingTap;

  const MeetingsBarList({
    required this.active,
    required this.archived,
    required this.onMeetingTap,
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
        if (archived.isNotEmpty) ...[
          if (active.isNotEmpty) const Divider(),
          ExpansionTile(
            key: const PageStorageKey(MeetingsBarList),
            shape: const Border(),
            collapsedShape: const Border(),
            tilePadding: _tilePadding,
            textColor: onSurface,
            iconColor: onSurface,
            leading: const Icon(Symbols.inventory_2),
            title: Text(
              'اجتماعات مؤرشفة (${archived.length.inArabicDigits})',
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
  static const Key archivedHeader = ValueKey((
    MeetingsBarListKeys,
    #archivedHeader,
  ));
}
