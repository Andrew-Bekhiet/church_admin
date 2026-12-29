import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_labelled_toggle.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceViewOnlyMark extends StatelessWidget {
  static const double _iconSlotSize = 30;
  static const double _iconSize = 28;
  static const double _dashSize = 20;
  static const double _labelLineHeight = 1.2;

  final bool isMarked;
  final Widget markedIcon;
  final Color iconColor;
  final String label;
  final String semanticsLabel;

  const AttendanceViewOnlyMark({
    required this.isMarked,
    required this.markedIcon,
    required this.iconColor,
    required this.label,
    required this.semanticsLabel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: AttendanceLabelledToggle.totalWidth,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 1,
          children: [
            SizedBox.square(
              dimension: _iconSlotSize,
              child: IconTheme.merge(
                data: IconThemeData(color: iconColor, size: _iconSize),
                child: Center(
                  child: isMarked
                      ? markedIcon
                      : Icon(
                          Symbols.remove,
                          size: _dashSize,
                          color: colorScheme.onSurfaceVariant,
                        ),
                ),
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: TextTheme.of(context).labelMedium?.copyWith(
                color: isMarked
                    ? colorScheme.onSurface
                    : colorScheme.onSurfaceVariant,
                height: _labelLineHeight,
                fontWeight: isMarked ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
