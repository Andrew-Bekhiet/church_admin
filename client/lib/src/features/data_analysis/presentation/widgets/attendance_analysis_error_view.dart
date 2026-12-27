import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceAnalysisErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const AttendanceAnalysisErrorView({
    required this.error,
    required this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).dataAnalysis;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text(texts.errorView.loadFailed(error: error)),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(texts.errorView.retry),
          ),
        ],
      ),
    );
  }
}
