import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingListTile extends StatelessWidget {
  final Meeting meeting;
  final bool selected;
  final VoidCallback onTap;

  const MeetingListTile({
    required this.meeting,
    required this.selected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedForeground = theme.colorScheme.onSurfaceVariant;
    final subtitle = [
      meeting.service?.name,
      meeting.studyYear?.name,
      meeting.group?.name,
    ].nonNulls.where((s) => s.isNotEmpty).join(' • ');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: selected
          ? theme.colorScheme.secondaryContainer
          : theme.colorScheme.surfaceContainerHigh,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: const BorderRadius.all(Radius.circular(10)),
              side: BorderSide(color: selectedForeground, width: 2),
            )
          : null,
      child: MeetingColorStripe(
        key: MeetingColorStripeKeys.selfFor(meeting.id),
        color: meeting.color,
        child: ListTile(
          onTap: onTap,
          selected: selected,
          selectedColor: selectedForeground,
          title: Text(
            meeting.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Text(subtitle, key: MeetingListTileKeys.subtitle),
          trailing: selected
              ? const Icon(
                  Symbols.check_circle,
                  key: MeetingListTileKeys.selectedCheck,
                  size: 30,
                  fill: 1,
                  opticalSize: 40,
                )
              : null,
        ),
      ),
    );
  }
}

abstract final class MeetingListTileKeys extends WidgetKeys {
  static const Key subtitle = ValueKey((MeetingListTileKeys, #subtitle));
  static const Key selectedCheck = ValueKey(
    (MeetingListTileKeys, #selectedCheck),
  );
}
