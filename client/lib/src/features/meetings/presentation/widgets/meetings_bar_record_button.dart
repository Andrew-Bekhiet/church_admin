import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsBarRecordButton extends StatelessWidget {
  static const double _minHeight = 64;

  final Meeting meeting;
  final bool mayRecord;
  final VoidCallback onTap;

  const MeetingsBarRecordButton({
    required this.meeting,
    required this.mayRecord,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
                          mayRecord ? 'تسجيل الحضور' : 'عرض الحضور',
                          key: MeetingsBarRecordButtonKeys.label,
                          style: textTheme.titleMedium?.copyWith(
                            color: foreground,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          meeting.name,
                          key: MeetingsBarRecordButtonKeys.meetingName,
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

abstract final class MeetingsBarRecordButtonKeys extends WidgetKeys {
  static const Key label = ValueKey((MeetingsBarRecordButtonKeys, #label));
  static const Key meetingName = ValueKey((
    MeetingsBarRecordButtonKeys,
    #meetingName,
  ));
}
