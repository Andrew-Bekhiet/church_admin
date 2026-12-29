import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

class CAErrorWidget extends StatelessWidget {
  final FlutterErrorDetails details;

  const CAErrorWidget({required this.details, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.card,
      child: Center(
        child: Text(
          t.core.error.titleWithSummary(summary: details.summary),
        ),
      ),
    );
  }
}
