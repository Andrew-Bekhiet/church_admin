import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/tooltip_chip.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceViewOnlyChip extends StatelessWidget {
  static const Duration _explanationShowDuration = Duration(seconds: 8);

  final IconData icon;
  final String explanation;

  const AttendanceViewOnlyChip({
    required this.icon,
    required this.explanation,
  }) : super(key: AttendanceViewOnlyChipKeys.self);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: explanation,
      excludeSemantics: true,
      child: TooltipChip(
        icon: icon,
        text: Translations.of(context).attendance.viewOnlyChip.label,
        tooltip: explanation,
        tooltipShowDuration: _explanationShowDuration,
      ),
    );
  }
}

abstract final class AttendanceViewOnlyChipKeys extends WidgetKeys {
  static const Key self = ValueKey((AttendanceViewOnlyChipKeys, #self));
}
