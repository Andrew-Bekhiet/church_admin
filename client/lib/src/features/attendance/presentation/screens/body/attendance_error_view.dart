import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const AttendanceErrorView({
    required this.message,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: Text(Translations.of(context).attendance.loadedView.retry),
          ),
        ],
      ),
    );
  }
}
