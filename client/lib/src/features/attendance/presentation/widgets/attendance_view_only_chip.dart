import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceViewOnlyChip extends StatelessWidget {
  static const Duration _explanationShowDuration = Duration(seconds: 8);

  final IconData icon;
  final String explanation;

  const AttendanceViewOnlyChip({
    required this.icon,
    required this.explanation,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: AttendanceViewOnlyChipKeys.self,
      container: true,
      liveRegion: true,
      label: explanation,
      excludeSemantics: true,
      child: TooltipChip(
        icon: icon,
        text: 'للعرض',
        tooltip: explanation,
        tooltipShowDuration: _explanationShowDuration,
      ),
    );
  }
}

abstract final class AttendanceViewOnlyChipKeys extends WidgetKeys {
  static const Key self = ValueKey((AttendanceViewOnlyChipKeys, #self));
}
