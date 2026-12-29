import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsBarAttendanceButton extends StatelessWidget {
  static const double _minHeight = 64;

  final Meeting meeting;
  final bool canRecord;
  final VoidCallback onTap;

  const MeetingsBarAttendanceButton({
    required this.meeting,
    required this.canRecord,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings.meetingsBar;
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final foreground = colorScheme.onPrimaryContainer;

    return Semantics(
      button: true,
      child: Material(
        color: colorScheme.primaryContainer,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                spacing: 10,
                children: [
                  Icon(Symbols.productivity, color: foreground),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          canRecord
                              ? texts.recordAttendance
                              : texts.viewAttendance,
                          key: MeetingsBarAttendanceButtonKeys.label,
                          style: textTheme.titleMedium?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          meeting.name,
                          key: MeetingsBarAttendanceButtonKeys.meetingName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class MeetingsBarAttendanceButtonKeys extends WidgetKeys {
  static const Key label = ValueKey((MeetingsBarAttendanceButtonKeys, #label));
  static const Key meetingName = ValueKey((
    MeetingsBarAttendanceButtonKeys,
    #meetingName,
  ));
}
